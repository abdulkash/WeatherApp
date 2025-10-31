//
//  StorageServiceTests.swift
//  WeatherAppTests
//
//  Unit tests for StorageService
//

import XCTest
@testable import WeatherApp

final class StorageServiceTests: XCTestCase {

    var sut: StorageService!
    var mockUserDefaults: UserDefaults!

    override func setUp() {
        super.setUp()
        // Create a mock UserDefaults for testing
        mockUserDefaults = UserDefaults(suiteName: "TestDefaults")!
        mockUserDefaults.removePersistentDomain(forName: "TestDefaults")
        sut = StorageService(userDefaults: mockUserDefaults)
    }

    override func tearDown() {
        mockUserDefaults.removePersistentDomain(forName: "TestDefaults")
        mockUserDefaults = nil
        sut = nil
        super.tearDown()
    }

    func testSaveAndLoadFavorites() {
        // Given
        let cityInfo = CityInfo(name: "London", country: "GB", lat: 51.5074, lon: -0.1278)
        let favorite = FavoriteCity(from: cityInfo)

        // When
        sut.saveFavorites([favorite])
        let loaded = sut.loadFavorites()

        // Then
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded.first?.name, "London")
        XCTAssertEqual(loaded.first?.country, "GB")
    }

    func testAddFavorite() {
        // Given
        let cityInfo = CityInfo(name: "Paris", country: "FR", lat: 48.8566, lon: 2.3522)
        let favorite = FavoriteCity(from: cityInfo)

        // When
        sut.addFavorite(favorite)
        let favorites = sut.loadFavorites()

        // Then
        XCTAssertEqual(favorites.count, 1)
        XCTAssertEqual(favorites.first?.name, "Paris")
    }

    func testAddFavoriteMaxLimit() {
        // Given - Create 4 favorites
        let cities = [
            FavoriteCity(from: CityInfo(name: "London", country: "GB", lat: 51.5074, lon: -0.1278)),
            FavoriteCity(from: CityInfo(name: "Paris", country: "FR", lat: 48.8566, lon: 2.3522)),
            FavoriteCity(from: CityInfo(name: "Tokyo", country: "JP", lat: 35.6762, lon: 139.6503)),
            FavoriteCity(from: CityInfo(name: "New York", country: "US", lat: 40.7128, lon: -74.0060))
        ]

        // When - Add all 4
        cities.forEach { sut.addFavorite($0) }
        let favorites = sut.loadFavorites()

        // Then - Should only keep max (3)
        XCTAssertEqual(favorites.count, Constants.UI.maxFavoriteCities)
        // Most recent should be first (New York)
        XCTAssertEqual(favorites.first?.name, "New York")
    }

    func testRemoveFavorite() {
        // Given
        let cityInfo = CityInfo(name: "Berlin", country: "DE", lat: 52.5200, lon: 13.4050)
        let favorite = FavoriteCity(from: cityInfo)
        sut.addFavorite(favorite)

        // When
        sut.removeFavorite(favorite)
        let favorites = sut.loadFavorites()

        // Then
        XCTAssertEqual(favorites.count, 0)
    }

    func testIsFavorite() {
        // Given
        let cityInfo = CityInfo(name: "Madrid", country: "ES", lat: 40.4168, lon: -3.7038)
        let favorite = FavoriteCity(from: cityInfo)
        sut.addFavorite(favorite)

        // When
        let isFavorite = sut.isFavorite(cityInfo)

        // Then
        XCTAssertTrue(isFavorite)
    }

    func testIsNotFavorite() {
        // Given
        let cityInfo = CityInfo(name: "Rome", country: "IT", lat: 41.9028, lon: 12.4964)

        // When
        let isFavorite = sut.isFavorite(cityInfo)

        // Then
        XCTAssertFalse(isFavorite)
    }

    func testAddDuplicateFavorite() {
        // Given
        let cityInfo = CityInfo(name: "Dublin", country: "IE", lat: 53.3498, lon: -6.2603)
        let favorite1 = FavoriteCity(from: cityInfo)
        let favorite2 = FavoriteCity(from: cityInfo)

        // When
        sut.addFavorite(favorite1)
        sut.addFavorite(favorite2)
        let favorites = sut.loadFavorites()

        // Then - Should only have one, not duplicate
        XCTAssertEqual(favorites.count, 1)
    }
}
