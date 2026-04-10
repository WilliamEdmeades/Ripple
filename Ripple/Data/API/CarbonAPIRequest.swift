import Foundation

/// Builds URL requests for the official NESO Carbon Intensity API endpoints used by Ripple.
enum CarbonAPIRequest {
    static let baseURL = URL(string: "https://api.carbonintensity.org.uk")!

    case forecast48Hours(from: Date, outwardPostcode: String)
    case currentRegionalPostcode(outwardPostcode: String)

    func urlRequest(baseURL: URL = baseURL) throws -> URLRequest {
        let path: String

        switch self {
        case let .forecast48Hours(from, outwardPostcode):
            let normalizedPostcode = try OutwardPostcodeNormalizer.normalize(outwardPostcode)
            let pathDate = CarbonAPIDateParser.requestPathComponent(from: from)
            path = "/regional/intensity/\(pathDate)/fw48h/postcode/\(normalizedPostcode)"

        case let .currentRegionalPostcode(outwardPostcode):
            let normalizedPostcode = try OutwardPostcodeNormalizer.normalize(outwardPostcode)
            path = "/regional/postcode/\(normalizedPostcode)"
        }

        guard let url = URL(string: path, relativeTo: baseURL)?.absoluteURL else {
            throw CarbonAPIError.malformedURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.cachePolicy = .useProtocolCachePolicy
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return request
    }
}
