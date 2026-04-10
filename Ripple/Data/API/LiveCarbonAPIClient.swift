import Foundation

/// A live NESO API client backed by `URLSession`.
struct LiveCarbonAPIClient: CarbonAPIClient {
    private let session: URLSession
    private let decoder: JSONDecoder
    private let mapper: CarbonForecastMapper

    init(
        session: URLSession = LiveCarbonAPIClient.makeSession(),
        decoder: JSONDecoder = JSONDecoder(),
        mapper: CarbonForecastMapper = CarbonForecastMapper()
    ) {
        self.session = session
        self.decoder = decoder
        self.mapper = mapper
    }

    func forecast(for outwardPostcode: String, from startDate: Date) async throws -> [CarbonForecastSlot] {
        let request = try CarbonAPIRequest
            .forecast48Hours(from: startDate, outwardPostcode: outwardPostcode)
            .urlRequest()

        let response: CarbonForecastResponseDTO = try await decode(CarbonForecastResponseDTO.self, from: request)
        return try mapper.mapForecast(response)
    }

    func currentRegionalSlot(for outwardPostcode: String) async throws -> CarbonForecastSlot {
        let request = try CarbonAPIRequest
            .currentRegionalPostcode(outwardPostcode: outwardPostcode)
            .urlRequest()

        let response: CarbonCurrentRegionalResponseDTO = try await decode(CarbonCurrentRegionalResponseDTO.self, from: request)
        return try mapper.mapCurrentSlot(response)
    }

    private func decode<Response: Decodable>(_ type: Response.Type, from request: URLRequest) async throws -> Response {
        let data = try await data(for: request)

        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw CarbonAPIError.decodingFailure(underlying: error)
        }
    }

    private func data(for request: URLRequest) async throws -> Data {
        do {
            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw CarbonAPIError.networkFailure(underlying: URLError(.badServerResponse))
            }

            guard 200..<300 ~= httpResponse.statusCode else {
                throw CarbonAPIError.requestFailed(statusCode: httpResponse.statusCode)
            }

            return data
        } catch let error as CarbonAPIError {
            throw error
        } catch {
            throw CarbonAPIError.networkFailure(underlying: error)
        }
    }

    private static func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = URLCache(
            memoryCapacity: 4_000_000,
            diskCapacity: 20_000_000,
            diskPath: "RippleCarbonAPI"
        )
        configuration.requestCachePolicy = .useProtocolCachePolicy
        configuration.waitsForConnectivity = true
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 60
        configuration.httpAdditionalHeaders = [
            "Accept": "application/json"
        ]

        return URLSession(configuration: configuration)
    }
}
