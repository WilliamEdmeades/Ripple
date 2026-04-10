import Testing
@testable import Ripple

@Suite("Carbon Forecast DTO Decoding")
struct CarbonForecastDecodingTests {
    @Test("decodes the realistic regional postcode forecast fixture")
    func decodesRegionalForecastFixture() throws {
        let response = try TestFixtureLoader.decode(
            CarbonForecastResponseDTO.self,
            fromFixture: "regional-forecast-postcode-response.json"
        )

        #expect(response.data.regionID == 12)
        #expect(response.data.shortName == "South England")
        #expect(response.data.dnoRegion == "SSE South")
        #expect(response.data.slots.count == 2)
        #expect(response.data.slots.first?.from == "2026-04-09T18:00Z")
        #expect(response.data.slots.first?.intensity.forecast == 140)
        #expect(response.data.slots.first?.intensity.index == "moderate")
    }
}
