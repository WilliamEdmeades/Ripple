import Testing
@testable import Ripple

@Suite("Carbon Forecast Mapper")
struct CarbonForecastMapperTests {
    @Test("maps forecast DTOs to normalized domain slots")
    func mapsForecastDTOToDomainSlots() throws {
        let response = try TestFixtureLoader.decode(
            CarbonForecastResponseDTO.self,
            fromFixture: "regional-forecast-postcode-response.json"
        )
        let mapper = CarbonForecastMapper()

        let slots = try mapper.mapForecast(response)
        let firstSlot = try #require(slots.first)

        #expect(slots.count == 2)
        #expect(firstSlot.from == TestDateFactory.date(day: 9, hour: 18))
        #expect(firstSlot.to == TestDateFactory.date(day: 9, hour: 18, minute: 30))
        #expect(firstSlot.forecastIntensity == 140)
        #expect(firstSlot.regionName == "South England")
        #expect(firstSlot.regionID == 12)
        #expect(firstSlot.indexLabel == "moderate")
    }
}
