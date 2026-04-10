import Foundation
@testable import Ripple

actor TestCarbonAPIClient: CarbonAPIClient {
    private let forecastResult: Result<[CarbonForecastSlot], CarbonAPIError>
    private let currentSlotResult: Result<CarbonForecastSlot, CarbonAPIError>
    private var forecastRequests: [(postcode: String, startDate: Date)] = []

    init(
        forecastResult: Result<[CarbonForecastSlot], CarbonAPIError> = .success([]),
        currentSlotResult: Result<CarbonForecastSlot, CarbonAPIError> = .failure(.emptyForecast)
    ) {
        self.forecastResult = forecastResult
        self.currentSlotResult = currentSlotResult
    }

    func forecast(for outwardPostcode: String, from startDate: Date) async throws -> [CarbonForecastSlot] {
        forecastRequests.append((outwardPostcode, startDate))
        return try forecastResult.get()
    }

    func currentRegionalSlot(for outwardPostcode: String) async throws -> CarbonForecastSlot {
        try currentSlotResult.get()
    }

    func forecastRequestCount() -> Int {
        forecastRequests.count
    }

    func firstForecastPostcode() -> String? {
        forecastRequests.first?.postcode
    }
}
