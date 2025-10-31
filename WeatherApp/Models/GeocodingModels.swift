//
//  GeocodingModels.swift
//  WeatherApp
//
//  Data models for OpenWeather Geocoding API
//

import Foundation

/// City model from Geocoding API
struct City: Codable {
    let name: String
    let lat: Double
    let lon: Double
    let country: String
    let state: String?

    /// Display name for the city
    var displayName: String {
        if let state = state, !state.isEmpty {
            return "\(name), \(state), \(country)"
        }
        return "\(name), \(country)"
    }

    /// Short display name (city, country)
    var shortDisplayName: String {
        "\(name), \(country)"
    }

    /// Location context for search results (state, country OR just country)
    var locationContext: String {
        if let state = state, !state.isEmpty {
            return "\(state), \(country)"
        }
        return country
    }

    /// Convert to CityInfo
    func toCityInfo() -> CityInfo {
        CityInfo(name: name, country: country, lat: lat, lon: lon)
    }
}

/// Type alias for geocoding response (array of cities)
typealias GeocodingResponse = [City]

/// Saved favorite city model
struct FavoriteCity: Codable, Equatable {
    let name: String
    let country: String
    let lat: Double
    let lon: Double
    let savedDate: Date

    init(from city: City) {
        self.name = city.name
        self.country = city.country
        self.lat = city.lat
        self.lon = city.lon
        self.savedDate = Date()
    }

    init(from cityInfo: CityInfo) {
        self.name = cityInfo.name
        self.country = cityInfo.country
        self.lat = cityInfo.lat
        self.lon = cityInfo.lon
        self.savedDate = Date()
    }

    /// Display name
    var displayName: String {
        "\(name), \(country)"
    }

    /// Convert to CityInfo
    func toCityInfo() -> CityInfo {
        CityInfo(name: name, country: country, lat: lat, lon: lon)
    }

    static func == (lhs: FavoriteCity, rhs: FavoriteCity) -> Bool {
        lhs.name == rhs.name &&
        lhs.country == rhs.country &&
        lhs.lat == rhs.lat &&
        lhs.lon == rhs.lon
    }
}
