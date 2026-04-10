import Testing
@testable import Ripple

@Suite("Outward Postcode Normalizer")
struct OutwardPostcodeNormalizerTests {
    @Test("normalizes a full postcode to its outward code")
    func normalizesFullPostcode() throws {
        let normalized = try OutwardPostcodeNormalizer.normalize("rg10 9ab")

        #expect(normalized == "RG10")
    }

    @Test("keeps a valid outward postcode and uppercases it")
    func keepsOutwardPostcode() throws {
        let normalized = try OutwardPostcodeNormalizer.normalize(" m1 ")

        #expect(normalized == "M1")
    }

    @Test("rejects clearly invalid input")
    func rejectsInvalidInput() {
        do {
            _ = try OutwardPostcodeNormalizer.normalize("???")
            Issue.record("Expected invalid postcode error.")
        } catch let error as CarbonAPIError {
            guard case let .invalidPostcode(value) = error else {
                Issue.record("Expected invalid postcode error but received \(error).")
                return
            }

            #expect(value == "???")
        } catch {
            Issue.record("Expected CarbonAPIError.invalidPostcode but received \(error).")
        }
    }
}
