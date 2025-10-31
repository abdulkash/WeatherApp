//
//  CitySearchViewModel.swift
//  WeatherApp
//
//  ViewModel for City Search screen with debounced autocomplete
//

import Foundation

/// City Search ViewModel
final class CitySearchViewModel {
    // MARK: - Dependencies
    private let geocodingService: GeocodingServiceProtocol

    // MARK: - State
    @Published private(set) var searchResults: [City] = []
    @Published private(set) var isSearching = false
    @Published private(set) var errorMessage: String?

    // MARK: - Callbacks
    var onSearchComplete: (() -> Void)?

    private var searchTask: Task<Void, Never>?

    // MARK: - Initialization with DI
    init(geocodingService: GeocodingServiceProtocol = GeocodingService()) {
        self.geocodingService = geocodingService
    }

    // MARK: - Public Methods

    /// Search for cities with debouncing
    func search(query: String) {
        // Cancel previous search task
        searchTask?.cancel()

        // Clear results if query is too short
        guard query.count >= 2 else {
            searchResults = []
            isSearching = false
            onSearchComplete?()
            return
        }

        // Create new debounced search task
        searchTask = Task {
            // Debounce: wait before searching
            try? await Task.sleep(nanoseconds: UInt64(Constants.UI.searchDebounceInterval * 1_000_000_000))

            // Check if task was cancelled
            guard !Task.isCancelled else { return }

            await performSearch(query: query)
        }
    }

    /// Clear search results
    func clearResults() {
        searchTask?.cancel()
        searchResults = []
        errorMessage = nil
        isSearching = false
        onSearchComplete?()
    }

    // MARK: - Private Methods

    /// Perform the actual search
    private func performSearch(query: String) async {
        await MainActor.run {
            isSearching = true
        }

        do {
            let cities = try await geocodingService.searchCities(query: query)

            await MainActor.run {
                self.searchResults = cities
                self.isSearching = false
                self.onSearchComplete?()
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.searchResults = []
                self.isSearching = false
                self.onSearchComplete?()
            }
        }
    }
}
