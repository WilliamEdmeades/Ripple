import Foundation

/// The forecast response entry point returned by `/regional/intensity/{from}/fw48h/postcode/{postcode}`.
struct CarbonForecastResponseDTO: Decodable {
    let data: CarbonRegionalDataDTO
}

/// The current-region response entry point returned by `/regional/postcode/{postcode}`.
struct CarbonCurrentRegionalResponseDTO: Decodable {
    let data: [CarbonRegionalDataDTO]
}

struct CarbonRegionalDataDTO: Decodable {
    let regionID: Int?
    let dnoRegion: String?
    let shortName: String?
    let postcode: String?
    let slots: [CarbonRegionalSlotDTO]

    enum CodingKeys: String, CodingKey {
        case regionID = "regionid"
        case dnoRegion = "dnoregion"
        case shortName = "shortname"
        case postcode
        case slots = "data"
    }
}

struct CarbonRegionalSlotDTO: Decodable {
    let from: String
    let to: String
    let intensity: CarbonRegionalIntensityDTO
}

struct CarbonRegionalIntensityDTO: Decodable {
    let forecast: Int?
    let index: String?
}
