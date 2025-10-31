//
//  WeatherService.swift
//  WeatherApp
//
//  Service for fetching weather data
//

import Foundation

/// Protocol for weather operations - for DI and testing
protocol WeatherServiceProtocol {
    func fetchWeather(for city: String) async throws -> WeatherResponse
    func fetchWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse
}

/// Weather service implementation
final class WeatherService: WeatherServiceProtocol {
    private let networkManager: NetworkManagerProtocol

    // Dependency Injection via initializer
    init(networkManager: NetworkManagerProtocol = NetworkManager()) {
        self.networkManager = networkManager
    }

    /// Fetch weather by city name
    func fetchWeather(for city: String) async throws -> WeatherResponse {
        guard var components = URLComponents(string: APIConfig.currentWeatherURL) else {
            throw NetworkError.invalidURL
        }

        components.queryItems = [
            URLQueryItem(name: "q", value: city),
            URLQueryItem(name: "appid", value: APIConfig.apiKey),
            URLQueryItem(name: "units", value: Constants.API.units)
        ]

        guard let url = components.url else {
            throw NetworkError.invalidURL
        }

        return try await networkManager.fetch(url: url)
    }

    /// Fetch weather by coordinates (latitude, longitude)
    func fetchWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse {
        guard var components = URLComponents(string: APIConfig.currentWeatherURL) else {
            throw NetworkError.invalidURL
        }

        components.queryItems = [
            URLQueryItem(name: "lat", value: String(latitude)),
            URLQueryItem(name: "lon", value: String(longitude)),
            URLQueryItem(name: "appid", value: APIConfig.apiKey),
            URLQueryItem(name: "units", value: Constants.API.units)
        ]

        guard let url = components.url else {
            throw NetworkError.invalidURL
        }

        return try await networkManager.fetch(url: url)
    }
}
