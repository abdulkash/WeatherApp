//
//  WeatherModels.swift
//  WeatherApp
//
//  Data models for OpenWeather API responses
//

import Foundation

/// Main weather response from OpenWeather Current Weather API
struct WeatherResponse: Codable {
    let coord: Coordinates
    let weather: [Weather]
    let main: MainWeatherData
    let wind: Wind
    let clouds: Clouds
    let dt: Int
    let sys: SystemInfo
    let timezone: Int
    let id: Int
    let name: String

    /// Returns the first weather condition (primary)
    var primaryWeather: Weather? {
        weather.first
    }

    /// Returns temperature in Celsius (formatted)
    var temperatureString: String {
        String(format: "%.0f°", main.temp)
    }

    /// Returns weather description
    var weatherDescription: String {
        primaryWeather?.description.capitalized ?? ""
    }

    /// Returns feels like temperature
    var feelsLikeString: String {
        String(format: "%.0f°", main.feelsLike)
    }

    /// Returns high temperature
    var highTempString: String {
        String(format: "%.0f°", main.tempMax)
    }

    /// Returns low temperature
    var lowTempString: String {
        String(format: "%.0f°", main.tempMin)
    }
}

/// Coordinates model
struct Coordinates: Codable {
    let lat: Double
    let lon: Double
}

/// Weather condition model
struct Weather: Codable {
    let id: Int
    let main: String
    let description: String
    let icon: String

    /// Get SF Symbol name for weather icon
    var sfSymbolName: String {
        switch main.lowercased() {
        case "thunderstorm":
            return "cloud.bolt.fill"
        case "drizzle", "rain":
            return "cloud.rain.fill"
        case "snow":
            return "cloud.snow.fill"
        case "clear":
            return icon.contains("n") ? "moon.stars.fill" : "sun.max.fill"
        case "clouds":
            return icon.contains("n") ? "cloud.moon.fill" : "cloud.sun.fill"
        case "mist", "smoke", "haze", "dust", "fog", "sand", "ash":
            return "cloud.fog.fill"
        case "squall", "tornado":
            return "tornado"
        default:
            return "cloud.fill"
        }
    }
}

/// Main weather data (temperature, humidity, pressure)
struct MainWeatherData: Codable {
    let temp: Double
    let feelsLike: Double
    let tempMin: Double
    let tempMax: Double
    let pressure: Int
    let humidity: Int

    enum CodingKeys: String, CodingKey {
        case temp
        case feelsLike = "feels_like"
        case tempMin = "temp_min"
        case tempMax = "temp_max"
        case pressure
        case humidity
    }
}

/// Wind information
struct Wind: Codable {
    let speed: Double
    let deg: Int

    /// Wind speed in m/s formatted
    var speedString: String {
        String(format: "%.1f m/s", speed)
    }

    /// Wind direction as compass
    var direction: String {
        let directions = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let index = Int((Double(deg) + 22.5) / 45.0) % 8
        return directions[index]
    }
}

/// Cloud coverage
struct Clouds: Codable {
    let all: Int // Cloudiness percentage
}

/// System information (country, sunrise, sunset)
struct SystemInfo: Codable {
    let country: String
    let sunrise: Int
    let sunset: Int
}
