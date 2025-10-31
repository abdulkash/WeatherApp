//
//  Constants.swift
//  WeatherApp
//
//  App-wide constants
//

import Foundation

/// App-wide constants
enum Constants {
    /// Default cities to display when user has no favorites
    enum DefaultCities {
        static let cities = [
            CityInfo(name: "London", country: "GB", lat: 51.5074, lon: -0.1278),
            CityInfo(name: "New York", country: "US", lat: 40.7128, lon: -74.0060),
            CityInfo(name: "Tokyo", country: "JP", lat: 35.6762, lon: 139.6503)
        ]
    }

    /// UserDefaults keys
    enum UserDefaultsKeys {
        static let favoriteCities = "favoriteCities"
    }

    /// API parameters
    enum API {
        static let units = "metric" // Use metric units (Celsius, m/s)
        static let limit = 5 // Number of geocoding results
    }

    /// UI Constants
    enum UI {
        static let maxFavoriteCities = 3
        static let searchDebounceInterval: TimeInterval = 0.3
        static let cornerRadius: CGFloat = 16
        static let cardSpacing: CGFloat = 16
        static let horizontalPadding: CGFloat = 20
    }

    /// Notification names
    enum Notifications {
        static let favoritesDidChange = Notification.Name("FavoritesDidChange")
    }
}

/// Simple struct for city information
struct CityInfo: Codable {
    let name: String
    let country: String
    let lat: Double
    let lon: Double

    var displayName: String {
        "\(name), \(country)"
    }
}
