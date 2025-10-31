//
//  APIConfig.swift
//  WeatherApp
//
//  Configuration for OpenWeather API
//

import Foundation

/// Configuration for API endpoints and keys
/// - Note: Add your OpenWeather API key to use the app
struct APIConfig {
    /// OpenWeather API Key
    /// Get your free API key at: https://openweathermap.org/api
    static let apiKey = "ab15d8633e525b201659f8ecb95dc964"

    /// Base URL for OpenWeather API
    static let baseURL = "https://api.openweathermap.org/data/2.5"

    /// Base URL for OpenWeather Geocoding API
    static let geocodingBaseURL = "https://api.openweathermap.org/geo/1.0"

    /// Current weather endpoint
    static var currentWeatherURL: String {
        "\(baseURL)/weather"
    }

    /// Geocoding direct endpoint (search by city name)
    static var geocodingDirectURL: String {
        "\(geocodingBaseURL)/direct"
    }

    /// Check if API key is configured
    static var isConfigured: Bool {
        !apiKey.isEmpty
    }
}
