//
//  WeatherCardCell.swift
//  WeatherApp
//
//  Custom cell for displaying weather cards on home screen
//

import UIKit

final class WeatherCardCell: UITableViewCell {
    // MARK: - Reuse Identifier
    static let reuseIdentifier = "WeatherCardCell"

    // MARK: - IBOutlet Connections from Storyboard
    @IBOutlet weak var cityLabel: UILabel!
    @IBOutlet weak var temperatureLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var weatherIconView: UIImageView!
    @IBOutlet weak var loadingIndicator: UIActivityIndicatorView!

    // MARK: - Configuration
    func configure(with model: WeatherCardModel) {
        cityLabel.text = model.displayName
        temperatureLabel.text = model.temperature
        descriptionLabel.text = model.description

        if let iconName = model.weatherData?.primaryWeather?.sfSymbolName {
            weatherIconView.image = UIImage(systemName: iconName)
        } else {
            weatherIconView.image = UIImage(systemName: "cloud.fill")
        }

        if model.isLoading {
            loadingIndicator.startAnimating()
            temperatureLabel.alpha = 0.3
            descriptionLabel.alpha = 0.3
            weatherIconView.alpha = 0.3
        } else {
            loadingIndicator.stopAnimating()
            temperatureLabel.alpha = 1.0
            descriptionLabel.alpha = 1.0
            weatherIconView.alpha = 1.0
        }

        if let error = model.error {
            descriptionLabel.text = error
            descriptionLabel.textColor = .systemRed
        } else {
            descriptionLabel.textColor = .secondaryLabel
        }
    }
}
