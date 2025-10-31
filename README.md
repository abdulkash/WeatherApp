# WeatherApp

A modern iOS weather application built with Swift and UIKit, following MVVM architecture and SOLID principles.

## Youtube
https://youtu.be/9t-m1JwUr2o

## Features

- **Home Screen**: Display weather for 3 cities (mix of user favorites and default cities)
- **City Search**: Autocomplete search powered by OpenWeather Geocoding API
- **Weather Details**: Comprehensive weather information modal
- **Persistent Favorites**: Save up to 3 favorite cities
- **Pull to Refresh**: Update weather data anytime
- **Modern UI**: iOS Weather app-inspired design with SF Symbols

## Architecture

### MVVM (Model-View-ViewModel)
- **Models**: Codable data structures for Weather and City data
- **Views**: UIKit ViewControllers and custom cells
- **ViewModels**: Business logic and state management

### SOLID Principles
- **Single Responsibility**: Each class has one clear purpose
- **Open/Closed**: Protocol-based design for extensibility
- **Liskov Substitution**: Protocol conformance throughout
- **Interface Segregation**: Focused, specific protocols
- **Dependency Inversion**: Constructor injection for all dependencies

## Project Structure

```
WeatherApp/
├── Models/
│   ├── WeatherModels.swift       # Weather API response models
│   └── GeocodingModels.swift     # City and geocoding models
├── ViewModels/
│   ├── HomeViewModel.swift       # Home screen logic
│   ├── CitySearchViewModel.swift # Search with debouncing
│   └── WeatherDetailViewModel.swift
├── Views/
│   ├── Home/
│   │   ├── HomeViewController.swift
│   │   └── WeatherCardCell.swift
│   ├── Search/
│   │   ├── CitySearchViewController.swift
│   │   └── CitySearchCell.swift
│   └── Detail/
│       └── WeatherDetailViewController.swift
├── Services/
│   ├── NetworkManager.swift      # Generic URLSession wrapper
│   ├── WeatherService.swift      # Weather API calls
│   └── GeocodingService.swift    # City search API calls
├── Storage/
│   └── StorageService.swift      # UserDefaults persistence
├── Utilities/
│   ├── APIConfig.swift           # API configuration
│   ├── Constants.swift           # App constants
│   └── DI/
│       └── DIContainer.swift     # Dependency injection
└── Tests/
    ├── WeatherModelsTests.swift
    ├── HomeViewModelTests.swift
    └── StorageServiceTests.swift
```

## Setup Instructions

### Prerequisites
- **Xcode 15.0+**
- **iOS 15.0+**
- **OpenWeather API Key** (free tier)

### 1. Get API Key
1. Visit [OpenWeather API](https://openweathermap.org/api)
2. Sign up for a free account
3. Navigate to API Keys section
4. Copy your API key

### 2. Configure API Key
1. Open `WeatherApp/Utilities/APIConfig.swift`
2. Replace `YOUR_API_KEY_HERE` with your actual API key:

```swift
static let apiKey = "your_actual_api_key_here"
```

### 3. Build and Run
1. Open `WeatherApp.xcodeproj` in Xcode
2. Select a simulator or device
3. Press `Cmd + R` to build and run

## API Integration

### OpenWeather Current Weather API
```
GET https://api.openweathermap.org/data/2.5/weather
Parameters: lat, lon, appid, units=metric
```

### OpenWeather Geocoding API
```
GET https://api.openweathermap.org/geo/1.0/direct
Parameters: q (city name), limit, appid
```

## Dependency Injection

The app uses constructor injection throughout:

```swift
// Services injected into ViewModels
let viewModel = HomeViewModel(
    weatherService: WeatherService(),
    storageService: StorageService()
)

// DIContainer manages dependencies
let viewModel = DIContainer.shared.makeHomeViewModel()
```

## Testing

### Run Unit Tests
```bash
Cmd + U in Xcode
```

### Test Coverage
- **Model Tests**: JSON decoding, computed properties
- **ViewModel Tests**: Business logic with mock services
- **Storage Tests**: UserDefaults persistence

### Mock Services
```swift
final class MockWeatherService: WeatherServiceProtocol {
    var shouldFail = false
    func fetchWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse {
        // Mock implementation
    }
}
```

## UI Components

### Home Screen
- 3 weather cards (UITableView)
- Search field at bottom
- Pull-to-refresh

### Search Screen
- UISearchController with autocomplete
- Debounced search (0.3s)
- City results in table view

### Detail Modal
- Large temperature display
- Weather icon (SF Symbols)
- Detailed metrics:
  - Feels like temperature
  - High/Low temperatures
  - Humidity
  - Wind speed & direction
  - Atmospheric pressure

## Technologies

- **Language**: Swift 5.0
- **UI Framework**: UIKit with **Interface Builder & Storyboards**
- **Networking**: URLSession (async/await)
- **Persistence**: UserDefaults
- **Architecture**: MVVM
- **Testing**: XCTest
- **Concurrency**: Swift Concurrency (async/await, Task, TaskGroup)

## Storyboard Implementation

All UI is designed in **Main.storyboard** using Interface Builder:

### Storyboard Scenes
1. **Navigation Controller** (Initial View Controller)
2. **HomeViewController** - Table view with 3 weather card cells + search field
3. **WeatherCardCell** - Custom prototype cell in storyboard
4. **CitySearchViewController** - Search with UISearchController
5. **CitySearchCell** - Prototype cell for search results
6. **WeatherDetailViewController** - Modal detail view with scroll view

### Key Storyboard Features Used
- **@IBOutlet** connections for all UI elements
- **@IBAction** for button actions
- **Prototype cells** in table views
- **Storyboard segues** for navigation
- **Auto Layout constraints** in Interface Builder
- **Embed segues** for navigation controllers
- **Modal presentation** for detail view
- **User-defined runtime attributes** for card shadows/rounded corners

## Design Patterns

1. **MVVM**: Separation of concerns
2. **Dependency Injection**: Constructor injection
3. **Protocol-Oriented**: All services use protocols
4. **Singleton**: DIContainer (lazy initialization)
5. **Observer**: Property wrappers for state updates
6. **Factory**: DIContainer creates ViewModels

## Requirements Met

✅ MVVM architecture
✅ Swift with Storyboards
✅ SOLID principles
✅ Dependency injection
✅ Unit tests
✅ Multiple screens (Home, Search, Detail)
✅ View lifecycle demonstration
✅ OpenWeather API integration
✅ Persistent favorite cities

## Future Enhancements

- [ ] SwiftUI version
- [ ] Weather forecast (5-day)
- [ ] Location services (current location)
- [ ] Dark mode optimization
- [ ] Widget support
- [ ] Offline caching
- [ ] More comprehensive unit tests
- [ ] UI tests with XCUITest

## License

MIT License - See LICENSE file for details

## Author

Abdul Kash

## Acknowledgments

- Weather data provided by [OpenWeather](https://openweathermap.org/)
- Icons: SF Symbols
- Design inspiration: iOS Weather app
