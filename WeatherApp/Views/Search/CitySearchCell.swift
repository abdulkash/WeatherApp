//
//  CitySearchCell.swift
//  WeatherApp
//
//  Custom cell for displaying city search results
//

import UIKit

final class CitySearchCell: UITableViewCell {
    // MARK: - Reuse Identifier
    static let reuseIdentifier = "CitySearchCell"

    // MARK: - IBOutlet Connections from Storyboard
    @IBOutlet weak var cityNameLabel: UILabel!
    @IBOutlet weak var locationLabel: UILabel!

    // MARK: - Configuration
    func configure(with city: City) {
        cityNameLabel.text = city.name
        locationLabel.text = city.locationContext
    }
}
