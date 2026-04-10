import Foundation

enum TestFixtureLoader {
    private static let fixturesDirectoryURL = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appendingPathComponent("Fixtures", isDirectory: true)

    static func data(named name: String) throws -> Data {
        try Data(contentsOf: fixturesDirectoryURL.appendingPathComponent(name))
    }

    static func decode<T: Decodable>(
        _ type: T.Type,
        fromFixture name: String
    ) throws -> T {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(type, from: data(named: name))
    }
}
