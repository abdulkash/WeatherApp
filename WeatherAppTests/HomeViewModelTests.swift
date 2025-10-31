//
//  HomeViewModelTests.swift
//  WeatherAppTests
//
//  Unit tests for HomeViewModel
//

import XCTest
@testable import WeatherApp

// MARK: - Mock Services

final class MockWeatherService: WeatherServiceProtocol {
    var shouldFail = false
    var mockWeatherResponse: WeatherResponse?

    func fetchWeather(for city: String) async throws -> WeatherResponse {
        if shouldFail {
            throw NetworkError.noData
        }
        return mockWeatherResponse ?? createMockWeatherResponse()
    }

    func fetchWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse {
        if shouldFail {
            throw NetworkError.noData
        }
        return mockWeatherResponse ?? createMockWeatherResponse()
    }

    private func createMockWeatherResponse() -> WeatherResponse {
        WeatherResponse(
            coord: Coordinates(lat: 51.5074, lon: -0.1278),
            weather: [Weather(id: 800, main: "Clear", description: "clear sky", icon: "01d")],
            main: MainWeatherData(temp: 20.0, feelsLike: 19.0, tempMin: 18.0, tempMax: 22.0, pressure: 1013, humidity: 60),
            wind: Wind(speed: 3.5, deg: 180),
            clouds: Clouds(all: 0),
            dt: 1605182400,
            sys: SystemInfo(country: "GB", sunrise: 1605163140, sunset: 1605197340),
            timezone: 0,
            id: 2643743,
            name: "London"
        )
    }
}

final class MockStorageService: StorageServiceProtocol {
    var mockFavorites: [FavoriteCity] = []

    func saveFavorites(_ favorites: [FavoriteCity]) {
        mockFavorites = favorites
    }

    func loadFavorites() -> [FavoriteCity] {
        return mockFavorites
    }

    func addFavorite(_ city: FavoriteCity) {
        mockFavorites.insert(city, at: 0)
    }

    func removeFavorite(_ city: FavoriteCity) {
        mockFavorites.removeAll { $0 == city }
    }

    func isFavorite(_ city: CityInfo) -> Bool {
        return mockFavorites.contains { $0.name == city.name && $0.country == city.country }
    }
}

// MARK: - Tests

final class HomeViewModelTests: XCTestCase {

    var sut: HomeViewModel!
    var mockWeatherService: MockWeatherService!
    var mockStorageService: MockStorageService!

    override func setUp() {
        super.setUp()
        mockWeatherService = MockWeatherService()
        mockStorageService = MockStorageService()
        sut = HomeViewModel(
            weatherService: mockWeatherService,
            storageService: mockStorageService
        )
    }

    override func tearDown() {
        sut = nil
        mockWeatherService = nil
        mockStorageService = nil
        super.tearDown()
    }

    func testLoadDataWithNoFavorites() async {
        // Given - No favorites stored
        mockStorageService.mockFavorites = []

        // When
        await sut.loadData()

        // Then - Should load default cities
        XCTAssertEqual(sut.weatherCards.count, 3)
        XCTAssertFalse(sut.isLoading)
    }

    func testLoadDataWithFavorites() async {
        // Given - One favorite
        let favorite = FavoriteCity(from: CityInfo(name: "Paris", country: "FR", lat: 48.8566, lon: 2.3522))
        mockStorageService.mockFavorites = [favorite]

        // When
        await sut.loadData()

        // Then - Should have 3 cards (1 favorite + 2 defaults)
        XCTAssertEqual(sut.weatherCards.count, 3)
        XCTAssertEqual(sut.weatherCards.first?.cityInfo.name, "Paris")
    }

    func testAddFavorite() {
        // Given
        let city = City(name: "Berlin", lat: 52.5200, lon: 13.4050, country: "DE", state: nil)

        // When
        sut.addFavorite(city: city)

        // Then
        XCTAssertEqual(mockStorageService.mockFavorites.count, 1)
        XCTAssertEqual(mockStorageService.mockFavorites.first?.name, "Berlin")
    }

    func testLoadDataHandlesError() async {
        // Given - Service will fail
        mockWeatherService.shouldFail = true

        // When
        await sut.loadData()

        // Then - Should still create cards, but with error state
        XCTAssertEqual(sut.weatherCards.count, 3)
        XCTAssertNotNil(sut.weatherCards.first?.error)
    }

    func testRefresh() async {
        // Given
        await sut.loadData()
        let initialCardCount = sut.weatherCards.count

        // When
        await sut.refresh()

        // Then
        XCTAssertEqual(sut.weatherCards.count, initialCardCount)
        XCTAssertFalse(sut.isLoading)
    }
}
