//
//  WeatherDetailViewModel.swift
//  WeatherApp
//
//  ViewModel for Weather Detail modal screen
//

import Foundation

/// Weather Detail ViewModel
final class WeatherDetailViewModel {
    // MARK: - Dependencies
    private let weatherService: WeatherServiceProtocol

    // MARK: - State
    @Published private(set) var weatherData: WeatherResponse?
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let cityInfo: CityInfo

    // MARK: - Computed Properties
    var cityName: String {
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

    var feelsLike: String {
        guard let data = weatherData else { return "--°" }
        return data.feelsLikeString
    }

    var humidity: String {
        guard let data = weatherData else { return "--%" }
        return "\(data.main.humidity)%"
    }

    var windSpeed: String {
        guard let data = weatherData else { return "--" }
        return data.wind.speedString
    }

    var windDirection: String {
        guard let data = weatherData else { return "--" }
        return data.wind.direction
    }

    var highTemp: String {
        guard let data = weatherData else { return "--°" }
        return data.highTempString
    }

    var lowTemp: String {
        guard let data = weatherData else { return "--°" }
        return data.lowTempString
    }

    var pressure: String {
        guard let data = weatherData else { return "-- hPa" }
        return "\(data.main.pressure) hPa"
    }

    // MARK: - Initialization with DI
    init(
        cityInfo: CityInfo,
        weatherService: WeatherServiceProtocol = WeatherService()
    ) {
        self.cityInfo = cityInfo
        self.weatherService = weatherService
    }

    // MARK: - Public Methods

    /// Load weather data for the city
    func loadWeather() async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }

        do {
            let weather = try await weatherService.fetchWeather(
                latitude: cityInfo.lat,
                longitude: cityInfo.lon
            )

            await MainActor.run {
                self.weatherData = weather
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }

    /// Refresh weather data
    func refresh() async {
        await loadWeather()
    }
}
