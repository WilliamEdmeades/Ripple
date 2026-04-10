import SwiftData
import Testing
@testable import Ripple

@Suite("Live Forecast Repository")
@MainActor
struct LiveForecastRepositoryTests {
    private let cacheMapper = ForecastCacheMapper()

    @Test("returns cached forecast when the saved cache is still fresh")
    func returnsCachedForecastWhenCacheIsFresh() async throws {
        let container = try TestModelContainer.make()
        let context = ModelContext(container)
        let slots = DomainPreviewFactory.carbonForecastSlots()
        let cache = ForecastCache(
            postcode: "M1",
            fetchedAt: TestDateFactory.date(hour: 8, minute: 50),
            sourceMarker: "test"
        )
        try cache.replaceSlots(with: cacheMapper.cachedSlots(from: slots))
        context.insert(cache)
        try context.save()

        let client = TestCarbonAPIClient(
            forecastResult: .success([
                CarbonForecastSlot(
                    from: TestDateFactory.date(hour: 12),
                    to: TestDateFactory.date(hour: 12, minute: 30),
                    forecastIntensity: 70,
                    regionName: "North West England",
                    regionID: 3,
                    indexLabel: "low"
                )
            ])
        )
        let repository = LiveForecastRepository(
            apiClient: client,
            modelContainer: container,
            cachePolicy: ForecastCachePolicy(
                freshnessInterval: 30 * 60,
                sourceMarker: "test"
            ),
            cacheMapper: cacheMapper,
            now: { TestDateFactory.date(hour: 9) }
        )

        let result = await repository.forecast(
            for: "m1 1aa",
            from: TestDateFactory.date(hour: 8, minute: 45),
            policy: .standard
        )

        switch result {
        case let .cached(snapshot):
            #expect(snapshot.outwardPostcode == "M1")
            #expect(snapshot.slots == slots)
        default:
            Issue.record("Expected cached repository result.")
        }

        let requestCount = await client.forecastRequestCount()
        #expect(requestCount == 0)
    }

    @Test("fetches remotely and saves a normalized cache when no cache exists")
    func fetchesRemotelyAndSavesCache() async throws {
        let container = try TestModelContainer.make()
        let remoteSlots = DomainPreviewFactory.carbonForecastSlots()
        let client = TestCarbonAPIClient(forecastResult: .success(remoteSlots))
        let repository = LiveForecastRepository(
            apiClient: client,
            modelContainer: container,
            cachePolicy: ForecastCachePolicy(
                freshnessInterval: 30 * 60,
                sourceMarker: "test"
            ),
            cacheMapper: cacheMapper,
            now: { TestDateFactory.date(hour: 9) }
        )

        let result = await repository.forecast(
            for: "m1",
            from: TestDateFactory.date(hour: 8, minute: 45),
            policy: .standard
        )

        switch result {
        case let .fresh(snapshot):
            #expect(snapshot.outwardPostcode == "M1")
            #expect(snapshot.slots == remoteSlots)
        default:
            Issue.record("Expected fresh repository result.")
        }

        let context = ModelContext(container)
        let savedCache = try #require(
            context.fetch(FetchDescriptor<ForecastCache>()).first
        )

        #expect(savedCache.postcode == "M1")
        #expect(savedCache.sourceMarker == "test")
        #expect(try savedCache.decodedSlots().count == remoteSlots.count)

        let requestCount = await client.forecastRequestCount()
        #expect(requestCount == 1)
        let requestedPostcode = await client.firstForecastPostcode()
        #expect(requestedPostcode == "M1")
    }

    @Test("returns stale fallback when the remote refresh fails and old cache exists")
    func returnsStaleFallbackWhenRemoteFails() async throws {
        let container = try TestModelContainer.make()
        let context = ModelContext(container)
        let slots = DomainPreviewFactory.carbonForecastSlots()
        let cache = ForecastCache(
            postcode: "M1",
            fetchedAt: TestDateFactory.date(hour: 7),
            sourceMarker: "test"
        )
        try cache.replaceSlots(with: cacheMapper.cachedSlots(from: slots))
        context.insert(cache)
        try context.save()

        let client = TestCarbonAPIClient(forecastResult: .failure(.emptyForecast))
        let repository = LiveForecastRepository(
            apiClient: client,
            modelContainer: container,
            cachePolicy: ForecastCachePolicy(
                freshnessInterval: 30 * 60,
                sourceMarker: "test"
            ),
            cacheMapper: cacheMapper,
            now: { TestDateFactory.date(hour: 9) }
        )

        let result = await repository.forecast(
            for: "M1",
            from: TestDateFactory.date(hour: 8, minute: 45),
            policy: .standard
        )

        switch result {
        case let .staleFallback(snapshot, underlyingErrorDescription):
            #expect(snapshot.outwardPostcode == "M1")
            #expect(snapshot.slots == slots)
            #expect(underlyingErrorDescription == CarbonAPIError.emptyForecast.localizedDescription)
        default:
            Issue.record("Expected stale fallback repository result.")
        }

        let requestCount = await client.forecastRequestCount()
        #expect(requestCount == 1)
    }
}
