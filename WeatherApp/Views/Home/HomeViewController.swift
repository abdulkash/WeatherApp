//
//  HomeViewController.swift
//  WeatherApp
//
//  Main home screen with 3 weather cards
//

import UIKit

final class HomeViewController: UIViewController {
    // MARK: - IBOutlet Connections from Storyboard
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var loadingIndicator: UIActivityIndicatorView!

    // MARK: - Properties
    private var viewModel: HomeViewModel!

    private let searchController: UISearchController = {
        let controller = UISearchController(searchResultsController: nil)
        controller.obscuresBackgroundDuringPresentation = false
        controller.searchBar.placeholder = "Search for a city"
        controller.searchBar.autocapitalizationType = .words
        controller.hidesNavigationBarDuringPresentation = false
        return controller
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewModel()
        setupTableView()
        setupSearchController()
        setupNotificationObservers()
        loadWeatherData()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Refresh data when returning from detail view (in case favorites changed)
        Task {
            await viewModel.refresh()
            tableView.reloadData()
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Setup
    private func setupViewModel() {
        viewModel = DIContainer.shared.makeHomeViewModel()
    }

    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self

        // Add refresh control
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }

    private func setupSearchController() {
        searchController.searchBar.delegate = self
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
    }

    private func setupNotificationObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleFavoritesChanged),
            name: Constants.Notifications.favoritesDidChange,
            object: nil
        )
    }

    @objc private func handleFavoritesChanged() {
        Task {
            await viewModel.refresh()
            tableView.reloadData()
        }
    }

    // MARK: - Data Loading
    private func loadWeatherData() {
        Task {
            loadingIndicator.startAnimating()
            await viewModel.loadData()
            loadingIndicator.stopAnimating()
            tableView.reloadData()
        }
    }

    // MARK: - Actions
    @objc private func handleRefresh() {
        Task {
            await viewModel.refresh()
            tableView.reloadData()
            tableView.refreshControl?.endRefreshing()
        }
    }

    // MARK: - Navigation
    private func presentCitySearch() {
        // Dismiss search controller first
        searchController.isActive = false
        // Present city search modal
        performSegue(withIdentifier: "showCitySearch", sender: nil)
    }

    private func showWeatherDetail(for cityInfo: CityInfo) {
        performSegue(withIdentifier: "showWeatherDetail", sender: cityInfo)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showCitySearch" {
            if let navController = segue.destination as? UINavigationController,
               let searchVC = navController.viewControllers.first as? CitySearchViewController {
                searchVC.delegate = self
            }
        } else if segue.identifier == "showWeatherDetail" {
            if let navController = segue.destination as? UINavigationController,
               let detailVC = navController.viewControllers.first as? WeatherDetailViewController,
               let cityInfo = sender as? CityInfo {
                detailVC.cityInfo = cityInfo
            }
        }
    }
}

// MARK: - UITableViewDataSource
extension HomeViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.weatherCards.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: WeatherCardCell.reuseIdentifier,
            for: indexPath
        ) as? WeatherCardCell else {
            return UITableViewCell()
        }

        let cardModel = viewModel.weatherCards[indexPath.row]
        cell.configure(with: cardModel)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension HomeViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cardModel = viewModel.weatherCards[indexPath.row]
        showWeatherDetail(for: cardModel.cityInfo)
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

// MARK: - UISearchBarDelegate
extension HomeViewController: UISearchBarDelegate {
    func searchBarShouldBeginEditing(_ searchBar: UISearchBar) -> Bool {
        // When user taps search bar, present city search modal
        presentCitySearch()
        return false // Don't actually begin editing
    }
}

// MARK: - CitySearchDelegate
extension HomeViewController: CitySearchDelegate {
    func didSelectCity(_ city: City) {
        // Show detail modal (user can add to favorites from there)
        showWeatherDetail(for: city.toCityInfo())
    }
}
