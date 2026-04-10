import Foundation

/// Normalizes user-entered postcodes to the outward format expected by the regional API endpoints.
nonisolated enum OutwardPostcodeNormalizer {
    private static let outwardPattern = try! NSRegularExpression(pattern: "^[A-Z]{1,2}[0-9][A-Z0-9]?$")
    private static let fullPattern = try! NSRegularExpression(pattern: "^([A-Z]{1,2}[0-9][A-Z0-9]?)[0-9][A-Z]{2}$")

    static func normalize(_ value: String) throws -> String {
        let compact = value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .joined()

        guard compact.isEmpty == false else {
            throw CarbonAPIError.invalidPostcode(value)
        }

        if matches(outwardPattern, in: compact) {
            return compact
        }

        if let outward = captureGroup(in: compact, pattern: fullPattern) {
            return outward
        }

        throw CarbonAPIError.invalidPostcode(value)
    }

    private static func matches(_ pattern: NSRegularExpression, in value: String) -> Bool {
        let range = NSRange(value.startIndex..<value.endIndex, in: value)
        return pattern.firstMatch(in: value, options: [], range: range) != nil
    }

    private static func captureGroup(in value: String, pattern: NSRegularExpression) -> String? {
        let range = NSRange(value.startIndex..<value.endIndex, in: value)
        guard
            let match = pattern.firstMatch(in: value, options: [], range: range),
            let captureRange = Range(match.range(at: 1), in: value)
        else {
            return nil
        }

        return String(value[captureRange])
    }
}
