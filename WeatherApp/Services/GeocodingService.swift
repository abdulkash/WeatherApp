//
//  GeocodingService.swift
//  WeatherApp
//
//  Service for geocoding and city search
//

import Foundation

/// Protocol for geocoding operations - for DI and testing
protocol GeocodingServiceProtocol {
    func searchCities(query: String, limit: Int) async throws -> [City]
}
extension GeocodingServiceProtocol {
    // Provide a default implementation that omits `limit`
    func searchCities(query: String) async throws -> [City] {
        try await searchCities(query: query, limit: Constants.API.limit) // default limit
    }
}

/// Geocoding service implementation
final class GeocodingService: GeocodingServiceProtocol {
    private let networkManager: NetworkManagerProtocol

    // Dependency Injection via initializer
    init(networkManager: NetworkManagerProtocol = NetworkManager()) {
        self.networkManager = networkManager
    }

    /// Search for cities by name (autocomplete)
    func searchCities(query: String, limit: Int = Constants.API.limit) async throws -> [City] {
        // Don't search for empty or very short queries
        guard query.count >= 2 else {
            return []
        }

        guard var components = URLComponents(string: APIConfig.geocodingDirectURL) else {
            throw NetworkError.invalidURL
        }

        components.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "appid", value: APIConfig.apiKey)
        ]

        guard let url = components.url else {
            throw NetworkError.invalidURL
        }

        let cities: GeocodingResponse = try await networkManager.fetch(url: url)
        return cities
    }
}
