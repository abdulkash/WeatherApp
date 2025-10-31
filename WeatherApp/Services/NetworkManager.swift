//
//  NetworkManager.swift
//  WeatherApp
//
//  Generic network layer using URLSession
//

import Foundation

/// Network errors
enum NetworkError: LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case serverError(Int)
    case networkError(Error)
    case apiKeyMissing

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received from server"
        case .decodingError:
            return "Failed to decode response"
        case .serverError(let code):
            return "Server error: \(code)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .apiKeyMissing:
            return "API key not configured. Please add your OpenWeather API key to APIConfig.swift"
        }
    }
}

/// Protocol for network operations - for testability and DI
protocol NetworkManagerProtocol {
    func fetch<T: Decodable>(url: URL) async throws -> T
}

/// Network manager implementation using URLSession
final class NetworkManager: NetworkManagerProtocol {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    /// Generic fetch method for any Codable type
    func fetch<T: Decodable>(url: URL) async throws -> T {
        // Check if API key is configured
        guard APIConfig.isConfigured else {
            print("Missing API Key")
            throw NetworkError.apiKeyMissing
        }

        let (data, response) = try await session.data(from: url)
        
        
        print("Request Data: \(try JSONDecoder().decode(T.self, from: data))")
        print("Request Response: \(response)")

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.noData
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.serverError(httpResponse.statusCode)
        }

        do {
            let decoder = JSONDecoder()
            let decoded = try decoder.decode(T.self, from: data)
            return decoded
        } catch {
            print("Decoding error: \(error)")
            throw NetworkError.decodingError
        }
    }
}
