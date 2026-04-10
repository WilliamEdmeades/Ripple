import Foundation
import SwiftData

/// A live forecast repository backed by NESO network fetches and SwiftData cache storage.
actor LiveForecastRepository: ForecastRepository {
    private let apiClient: any CarbonAPIClient
    private let modelContainer: ModelContainer
    private let cachePolicy: ForecastCachePolicy
    private let cacheMapper: ForecastCacheMapper
    private let now: @Sendable () -> Date

    init(
        apiClient: any CarbonAPIClient,
        modelContainer: ModelContainer,
        cachePolicy: ForecastCachePolicy,
        cacheMapper: ForecastCacheMapper,
        now: @escaping @Sendable () -> Date = { .now }
    ) {
        self.apiClient = apiClient
        self.modelContainer = modelContainer
        self.cachePolicy = cachePolicy
        self.cacheMapper = cacheMapper
        self.now = now
    }

    func forecast(
        for outwardPostcode: String,
        from startDate: Date,
        policy: ForecastRequestPolicy
    ) async -> ForecastRepositoryResult {
        do {
            let normalizedPostcode = try OutwardPostcodeNormalizer.normalize(outwardPostcode)
            let currentDate = now()
            let context = ModelContext(modelContainer)
            let cacheEntry = try fetchCache(for: normalizedPostcode, context: context)
            let cachedSnapshot = try cachedSnapshot(from: cacheEntry, postcode: normalizedPostcode, startDate: startDate)

            if
                policy == .standard,
                let cacheEntry,
                let cachedSnapshot,
                cachePolicy.isFresh(fetchedAt: cacheEntry.fetchedAt, now: currentDate)
            {
                return .cached(cachedSnapshot)
            }

            do {
                let remoteSlots = try await apiClient.forecast(for: normalizedPostcode, from: startDate)
                let freshDate = now()
                let normalizedSlots = cacheMapper.normalizedSlots(from: remoteSlots, startingAt: startDate)

                guard normalizedSlots.isEmpty == false else {
                    throw CarbonAPIError.emptyForecast
                }

                let snapshot = ForecastSnapshot(
                    outwardPostcode: normalizedPostcode,
                    fetchedAt: freshDate,
                    sourceMarker: cachePolicy.sourceMarker,
                    slots: normalizedSlots
                )

                do {
                    try upsertCache(
                        existingCache: cacheEntry,
                        snapshot: snapshot,
                        context: context
                    )
                } catch {
                    // Fresh remote data is still usable even if cache persistence fails.
                }

                return .fresh(snapshot)
            } catch {
                if let cachedSnapshot {
                    return .staleFallback(
                        cachedSnapshot,
                        underlyingErrorDescription: error.localizedDescription
                    )
                }

                return .failure(ForecastRepositoryFailure(error: error))
            }
        } catch {
            return .failure(ForecastRepositoryFailure(error: error))
        }
    }

    private func fetchCache(for postcode: String, context: ModelContext) throws -> ForecastCache? {
        var descriptor = FetchDescriptor<ForecastCache>(
            predicate: #Predicate { cache in
                cache.postcode == postcode
            },
            sortBy: [SortDescriptor(\.fetchedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 1

        return try context.fetch(descriptor).first
    }

    private func cachedSnapshot(
        from cache: ForecastCache?,
        postcode: String,
        startDate: Date
    ) throws -> ForecastSnapshot? {
        guard let cache else {
            return nil
        }

        let slots = try cacheMapper.domainSlots(from: cache, startingAt: startDate)
        guard slots.isEmpty == false else {
            return nil
        }

        return ForecastSnapshot(
            outwardPostcode: postcode,
            fetchedAt: cache.fetchedAt,
            sourceMarker: cache.sourceMarker,
            slots: slots
        )
    }

    private func upsertCache(
        existingCache: ForecastCache?,
        snapshot: ForecastSnapshot,
        context: ModelContext
    ) throws {
        let cache = existingCache ?? ForecastCache(
            postcode: snapshot.outwardPostcode,
            sourceMarker: snapshot.sourceMarker
        )

        cache.postcode = snapshot.outwardPostcode
        cache.fetchedAt = snapshot.fetchedAt
        cache.sourceMarker = snapshot.sourceMarker
        try cache.replaceSlots(with: cacheMapper.cachedSlots(from: snapshot.slots))

        if existingCache == nil {
            context.insert(cache)
        }

        try context.save()
    }
}
