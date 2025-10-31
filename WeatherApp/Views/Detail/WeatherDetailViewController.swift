//
//  WeatherDetailViewController.swift
//  WeatherApp
//
//  Detailed weather modal screen
//

import UIKit

final class WeatherDetailViewController: UIViewController {
    // MARK: - IBOutlet Connections from Storyboard
    @IBOutlet weak var cityNameLabel: UILabel!
    @IBOutlet weak var weatherIconView: UIImageView!
    @IBOutlet weak var temperatureLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var feelsLikeLabel: UILabel!
    @IBOutlet weak var highTempLabel: UILabel!
    @IBOutlet weak var lowTempLabel: UILabel!
    @IBOutlet weak var humidityLabel: UILabel!
    @IBOutlet weak var windLabel: UILabel!
    @IBOutlet weak var loadingIndicator: UIActivityIndicatorView!

    // MARK: - Properties
    private var viewModel: WeatherDetailViewModel!
    private var storageService: StorageServiceProtocol!
    var cityInfo: CityInfo!

    private var heartButton: UIBarButtonItem!

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewModel()
        setupStorageService()
        setupNavigationBar()
        loadWeatherData()
    }

    // MARK: - Setup
    private func setupViewModel() {
        viewModel = DIContainer.shared.makeWeatherDetailViewModel(cityInfo: cityInfo)
    }

    private func setupStorageService() {
        storageService = DIContainer.shared.storageService
    }

    private func setupNavigationBar() {
        // Create dismiss button (left side)
        let dismissButton = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(dismissModal)
        )
        navigationItem.leftBarButtonItem = dismissButton

        // Create heart button (right side)
        heartButton = UIBarButtonItem(
            image: UIImage(systemName: "heart"),
            style: .plain,
            target: self,
            action: #selector(toggleFavorite)
        )
        navigationItem.rightBarButtonItem = heartButton
        updateFavoriteButton()
    }

    @objc private func dismissModal() {
        dismiss(animated: true)
    }

    // MARK: - Data Loading
    private func loadWeatherData() {
        Task {
            showLoadingState()
            await viewModel.loadWeather()
            showContentState()
            updateUI()
        }
    }

    private func showLoadingState() {
        // Show loading indicator
        loadingIndicator.startAnimating()

        // Hide all content
        cityNameLabel.isHidden = true
        weatherIconView.isHidden = true
        temperatureLabel.isHidden = true
        descriptionLabel.isHidden = true
        feelsLikeLabel.isHidden = true
        highTempLabel.isHidden = true
        lowTempLabel.isHidden = true
        humidityLabel.isHidden = true
        windLabel.isHidden = true
    }

    private func showContentState() {
        // Hide loading indicator
        loadingIndicator.stopAnimating()

        // Show all content
        cityNameLabel.isHidden = false
        weatherIconView.isHidden = false
        temperatureLabel.isHidden = false
        descriptionLabel.isHidden = false
        feelsLikeLabel.isHidden = false
        highTempLabel.isHidden = false
        lowTempLabel.isHidden = false
        humidityLabel.isHidden = false
        windLabel.isHidden = false
    }

    private func updateUI() {
        cityNameLabel.text = viewModel.cityName
        temperatureLabel.text = viewModel.temperature
        descriptionLabel.text = viewModel.description
        weatherIconView.image = UIImage(systemName: viewModel.weatherIcon)

        // Update detail labels
        feelsLikeLabel.text = "Feels like: \(viewModel.feelsLike)"
        highTempLabel.text = "High: \(viewModel.highTemp)"
        lowTempLabel.text = "Low: \(viewModel.lowTemp)"
        humidityLabel.text = "Humidity: \(viewModel.humidity)"
        windLabel.text = "Wind: \(viewModel.windSpeed) \(viewModel.windDirection)"
    }

    // MARK: - Favorite Management
    @objc private func toggleFavorite() {
        let favoriteCity = FavoriteCity(from: cityInfo)
        var message = ""

        if isFavorite {
            // Remove from favorites
            storageService.removeFavorite(favoriteCity)
            message = "Removed from favorites"
        } else {
            // Add to favorites
            let wasReplaced = storageService.addFavorite(favoriteCity)
            message = wasReplaced ? "Added to favorites (oldest replaced)" : "Added to favorites"
        }

        // Update button appearance
        updateFavoriteButton()

        // Notify home view to refresh
        NotificationCenter.default.post(name: Constants.Notifications.favoritesDidChange, object: nil)

        // Notify user
        showToast(message: message)
    }

    private var isFavorite: Bool {
        storageService.isFavorite(cityInfo)
    }

    private func updateFavoriteButton() {
        let heartIconName = isFavorite ? "heart.fill" : "heart"
        heartButton.image = UIImage(systemName: heartIconName)
        heartButton.tintColor = isFavorite ? .systemRed : .systemGray
    }

    private func showToast(message: String) {
        // Simple toast feedback
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        present(alert, animated: true)

        // Auto dismiss after 1 second
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            alert.dismiss(animated: true)
        }
    }
}
