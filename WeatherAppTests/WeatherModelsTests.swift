//
//  WeatherModelsTests.swift
//  WeatherAppTests
//
//  Unit tests for Weather data models
//

import XCTest
@testable import WeatherApp

final class WeatherModelsTests: XCTestCase {

    // MARK: - Weather Model Tests

    func testWeatherResponseDecoding() throws {
        // Given
        let json = """
        {
            "coord": {"lon": -0.1257, "lat": 51.5085},
            "weather": [
                {
                    "id": 803,
                    "main": "Clouds",
                    "description": "broken clouds",
                    "icon": "04d"
                }
            ],
            "main": {
                "temp": 15.5,
                "feels_like": 14.8,
                "temp_min": 13.2,
                "temp_max": 17.3,
                "pressure": 1013,
                "humidity": 72
            },
            "wind": {
                "speed": 4.12,
                "deg": 250
            },
            "clouds": {
                "all": 75
            },
            "dt": 1605182400,
            "sys": {
                "country": "GB",
                "sunrise": 1605163140,
                "sunset": 1605197340
            },
            "timezone": 0,
            "id": 2643743,
            "name": "London"
        }
        """

        let data = json.data(using: .utf8)!

        // When
        let decoder = JSONDecoder()
        let weatherResponse = try decoder.decode(WeatherResponse.self, from: data)

        // Then
        XCTAssertEqual(weatherResponse.name, "London")
        XCTAssertEqual(weatherResponse.main.temp, 15.5)
        XCTAssertEqual(weatherResponse.main.humidity, 72)
        XCTAssertEqual(weatherResponse.sys.country, "GB")
        XCTAssertEqual(weatherResponse.weather.first?.main, "Clouds")
        XCTAssertEqual(weatherResponse.weather.first?.description, "broken clouds")
    }

    func testTemperatureString() throws {
        // Given
        let json = """
        {
            "coord": {"lon": 0, "lat": 0},
            "weather": [{"id": 800, "main": "Clear", "description": "clear sky", "icon": "01d"}],
            "main": {"temp": 25.7, "feels_like": 25.0, "temp_min": 24.0, "temp_max": 27.0, "pressure": 1013, "humidity": 60},
            "wind": {"speed": 3.5, "deg": 180},
            "clouds": {"all": 0},
            "dt": 1605182400,
            "sys": {"country": "US", "sunrise": 1605163140, "sunset": 1605197340},
            "timezone": 0,
            "id": 12345,
            "name": "Test City"
        }
        """
        let data = json.data(using: .utf8)!
        let weatherResponse = try JSONDecoder().decode(WeatherResponse.self, from: data)

        // When
        let tempString = weatherResponse.temperatureString

        // Then
        XCTAssertEqual(tempString, "26°") // Rounded
    }

    func testWeatherIconMapping() {
        // Test various weather conditions map to correct SF Symbols

        let testCases: [(String, String)] = [
            ("Thunderstorm", "cloud.bolt.fill"),
            ("Rain", "cloud.rain.fill"),
            ("Snow", "cloud.snow.fill"),
            ("Clear", "sun.max.fill"),
            ("Clouds", "cloud.sun.fill"),
            ("Fog", "cloud.fog.fill")
        ]

        for (weatherMain, expectedIcon) in testCases {
            let weather = Weather(id: 1, main: weatherMain, description: "", icon: "01d")
            XCTAssertTrue(weather.sfSymbolName.contains(expectedIcon.split(separator: ".").first!))
        }
    }

    func testWindDirection() {
        // Test wind direction conversion

        let testCases: [(Int, String)] = [
            (0, "N"),
            (45, "NE"),
            (90, "E"),
            (135, "SE"),
            (180, "S"),
            (225, "SW"),
            (270, "W"),
            (315, "NW"),
            (360, "N")
        ]

        for (degrees, expectedDirection) in testCases {
            let wind = Wind(speed: 5.0, deg: degrees)
            XCTAssertEqual(wind.direction, expectedDirection)
        }
    }

    func testWindSpeedString() {
        let wind = Wind(speed: 4.567, deg: 90)
        XCTAssertEqual(wind.speedString, "4.6 m/s")
    }

    // MARK: - City Model Tests

    func testCityDisplayName() {
        // With state
        let cityWithState = City(name: "New York", lat: 40.7128, lon: -74.0060, country: "US", state: "NY")
        XCTAssertEqual(cityWithState.displayName, "New York, NY, US")

        // Without state
        let cityWithoutState = City(name: "London", lat: 51.5074, lon: -0.1278, country: "GB", state: nil)
        XCTAssertEqual(cityWithoutState.displayName, "London, GB")
    }

    func testFavoriteCityCreation() {
        let city = City(name: "Tokyo", lat: 35.6762, lon: 139.6503, country: "JP", state: nil)
        let favorite = FavoriteCity(from: city)

        XCTAssertEqual(favorite.name, "Tokyo")
        XCTAssertEqual(favorite.country, "JP")
        XCTAssertEqual(favorite.lat, 35.6762)
        XCTAssertEqual(favorite.lon, 139.6503)
    }

    func testFavoriteCityEquality() {
        let city1 = City(name: "Paris", lat: 48.8566, lon: 2.3522, country: "FR", state: nil)
        let city2 = City(name: "Paris", lat: 48.8566, lon: 2.3522, country: "FR", state: nil)

        let favorite1 = FavoriteCity(from: city1)
        let favorite2 = FavoriteCity(from: city2)

        XCTAssertEqual(favorite1, favorite2)
    }
}
