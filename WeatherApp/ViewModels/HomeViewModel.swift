//
//  HomeViewModel.swift
//  WeatherApp
//
//  ViewModel for Home screen - manages 3 weather cards
//

import Foundation

/// Model for a weather card on home screen
struct WeatherCardModel {
    let cityInfo: CityInfo
    var weatherData: WeatherResponse?
    var isLoading: Bool
    var error: String?

    var displayName: String {
        cityInfo.displayName
    }

    var temperature: String {
        weatherData?.temperatureString ?? "--°"
    }

    var description: String {
        weatherData?.weatherDescription ?? ""
    }

    var weatherIcon: String {
        weatherData?.primaryWeather?.sfSymbolName ?? "cloud.fill"
    }
}

/// Home ViewModel
final class HomeViewModel {
    // MARK: - Dependencies
    private let weatherService: WeatherServiceProtocol
    private let storageService: StorageServiceProtocol

    // MARK: - Published State
    @Published private(set) var weatherCards: [WeatherCardModel] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    // MARK: - Initialization with DI
    init(
        weatherService: WeatherServiceProtocol = WeatherService(),
        storageService: StorageServiceProtocol = StorageService()
    ) {
        self.weatherService = weatherService
        self.storageService = storageService
    }

    // MARK: - Public Methods

    /// Load initial data (favorites + defaults)
    func loadData() async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }

        // Get cities to display
        let citiesToDisplay = getCitiesToDisplay()

        // Create initial card models
        await MainActor.run {
            weatherCards = citiesToDisplay.map { city in
                WeatherCardModel(
                    cityInfo: city,
                    weatherData: nil,
                    isLoading: true,
                    error: nil
                )
            }
        }

        // Fetch weather for each city
        await fetchWeatherForAllCities()

        await MainActor.run {
            isLoading = false
        }
    }

    /// Refresh weather data
    func refresh() async {
        await loadData()
    }

    /// Add a new favorite city
    func addFavorite(city: City) {
        let favoriteCity = FavoriteCity(from: city)
        storageService.addFavorite(favoriteCity)
    }

    // MARK: - Private Methods

    /// Get cities to display (mix of favorites + defaults)
    private func getCitiesToDisplay() -> [CityInfo] {
        let favorites = storageService.loadFavorites()
        var cities: [CityInfo] = favorites.map { $0.toCityInfo() }

        // Fill remaining slots with defaults
        let remainingSlots = Constants.UI.maxFavoriteCities - cities.count
        if remainingSlots > 0 {
            let defaultCities = Constants.DefaultCities.cities.prefix(remainingSlots)
            cities.append(contentsOf: defaultCities)
        }

        return Array(cities.prefix(Constants.UI.maxFavoriteCities))
    }

    /// Fetch weather for all cities
    private func fetchWeatherForAllCities() async {
        await withTaskGroup(of: (Int, Result<WeatherResponse, Error>).self) { group in
            // Create tasks for each city
            for (index, card) in weatherCards.enumerated() {
                group.addTask {
                    do {
                        let weather = try await self.weatherService.fetchWeather(
                            latitude: card.cityInfo.lat,
                            longitude: card.cityInfo.lon
                        )
                        return (index, .success(weather))
                    } catch {
                        return (index, .failure(error))
                    }
                }
            }

            // Collect results
            for await (index, result) in group {
                await MainActor.run {
                    switch result {
                    case .success(let weather):
                        weatherCards[index].weatherData = weather
                        weatherCards[index].isLoading = false
                    case .failure(let error):
                        weatherCards[index].error = error.localizedDescription
                        weatherCards[index].isLoading = false
                    }
                }
            }
        }
    }
}

// MARK: - Published Property Wrapper (for observation)
@propertyWrapper
struct Published<Value> {
    private var value: Value
    var wrappedValue: Value {
        get { value }
        set { value = newValue }
    }

    init(wrappedValue: Value) {
        self.value = wrappedValue
    }
}
