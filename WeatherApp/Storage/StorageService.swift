//
//  StorageService.swift
//  WeatherApp
//
//  Service for persisting favorite cities
//

import Foundation

/// Protocol for storage operations - for DI and testing
protocol StorageServiceProtocol {
    func saveFavorites(_ favorites: [FavoriteCity])
    func loadFavorites() -> [FavoriteCity]
    func addFavorite(_ city: FavoriteCity) -> Bool
    func removeFavorite(_ city: FavoriteCity)
    func isFavorite(_ city: CityInfo) -> Bool
}

/// Storage service using UserDefaults
final class StorageService: StorageServiceProtocol {
    private let userDefaults: UserDefaults

    // Dependency Injection via initializer
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    /// Save all favorites to UserDefaults
    func saveFavorites(_ favorites: [FavoriteCity]) {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(favorites)
            userDefaults.set(data, forKey: Constants.UserDefaultsKeys.favoriteCities)
        } catch {
            print("Error saving favorites: \(error)")
        }
    }

    /// Load favorites from UserDefaults
    func loadFavorites() -> [FavoriteCity] {
        guard let data = userDefaults.data(forKey: Constants.UserDefaultsKeys.favoriteCities) else {
            return []
        }

        do {
            let decoder = JSONDecoder()
            let favorites = try decoder.decode([FavoriteCity].self, from: data)
            return favorites
        } catch {
            print("Error loading favorites: \(error)")
            return []
        }
    }

    /// Add a favorite city (max 3)
    /// - Returns: true if an old favorite was replaced, false otherwise
    func addFavorite(_ city: FavoriteCity) -> Bool {
        var favorites = loadFavorites()

        // Check if already a favorite
        let alreadyFavorite = favorites.contains { $0 == city }

        // Check if at max capacity before adding
        let wasAtMaxCapacity = favorites.count >= Constants.UI.maxFavoriteCities && !alreadyFavorite

        // Remove if already exists
        favorites.removeAll { $0 == city }

        // Add to beginning
        favorites.insert(city, at: 0)

        // Keep only max allowed
        if favorites.count > Constants.UI.maxFavoriteCities {
            favorites = Array(favorites.prefix(Constants.UI.maxFavoriteCities))
        }

        saveFavorites(favorites)
        return wasAtMaxCapacity
    }

    /// Remove a favorite city
    func removeFavorite(_ city: FavoriteCity) {
        var favorites = loadFavorites()
        favorites.removeAll { $0 == city }
        saveFavorites(favorites)
    }

    /// Check if a city is in favorites
    func isFavorite(_ city: CityInfo) -> Bool {
        let favorites = loadFavorites()
        return favorites.contains { $0.name == city.name && $0.country == city.country }
    }
}
