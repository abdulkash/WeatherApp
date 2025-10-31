//
//  DIContainer.swift
//  WeatherApp
//
//  Dependency Injection Container
//

import Foundation

/// Dependency Injection Container - Single Responsibility: managing dependencies
final class DIContainer {
    // MARK: - Singleton
    static let shared = DIContainer()

    // MARK: - Services (lazy initialized)
    private(set) lazy var networkManager: NetworkManagerProtocol = NetworkManager()
    private(set) lazy var weatherService: WeatherServiceProtocol = WeatherService(networkManager: networkManager)
    private(set) lazy var geocodingService: GeocodingServiceProtocol = GeocodingService(networkManager: networkManager)
    private(set) lazy var storageService: StorageServiceProtocol = StorageService()

    // MARK: - Initialization
    private init() {}

    // MARK: - Factory Methods for ViewModels

    /// Create HomeViewModel with injected dependencies
    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(
            weatherService: weatherService,
            storageService: storageService
        )
    }

    /// Create CitySearchViewModel with injected dependencies
    func makeCitySearchViewModel() -> CitySearchViewModel {
        CitySearchViewModel(geocodingService: geocodingService)
    }

    /// Create WeatherDetailViewModel with injected dependencies
    func makeWeatherDetailViewModel(cityInfo: CityInfo) -> WeatherDetailViewModel {
        WeatherDetailViewModel(
            cityInfo: cityInfo,
            weatherService: weatherService
        )
    }
}

// MARK: - Testing Support
extension DIContainer {
    /// Create test container with mock services
    static func makeTestContainer(
        networkManager: NetworkManagerProtocol? = nil,
        weatherService: WeatherServiceProtocol? = nil,
        geocodingService: GeocodingServiceProtocol? = nil,
        storageService: StorageServiceProtocol? = nil
    ) -> DIContainer {
        let container = DIContainer()

        if let networkManager = networkManager {
            container.networkManager = networkManager
        }
        if let weatherService = weatherService {
            container.weatherService = weatherService
        }
        if let geocodingService = geocodingService {
            container.geocodingService = geocodingService
        }
        if let storageService = storageService {
            container.storageService = storageService
        }

        return container
    }
}
