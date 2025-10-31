//
//  CitySearchViewController.swift
//  WeatherApp
//
//  City search screen with autocomplete
//

import UIKit

// MARK: - Delegate Protocol
protocol CitySearchDelegate: AnyObject {
    func didSelectCity(_ city: City)
}

final class CitySearchViewController: UIViewController {
    // MARK: - IBOutlet Connections from Storyboard
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var emptyStateLabel: UILabel!
    @IBOutlet weak var loadingIndicator: UIActivityIndicatorView!
    @IBOutlet weak var emptyLabelCenterYConstraint: NSLayoutConstraint!

    // MARK: - Properties
    private var viewModel: CitySearchViewModel!
    weak var delegate: CitySearchDelegate?

    private let searchController: UISearchController = {
        let controller = UISearchController(searchResultsController: nil)
        controller.obscuresBackgroundDuringPresentation = false
        controller.searchBar.placeholder = "Search for a city"
        controller.searchBar.autocapitalizationType = .words
        return controller
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewModel()
        setupTableView()
        setupSearchController()
        setupKeyboardHandling()
        updateEmptyState()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Show keyboard immediately
        searchController.searchBar.becomeFirstResponder()
    }

    // MARK: - Setup
    private func setupViewModel() {
        viewModel = DIContainer.shared.makeCitySearchViewModel()

        // Set up callback to update UI when search completes
        viewModel.onSearchComplete = { [weak self] in
            DispatchQueue.main.async {
                self?.updateUI()
            }
        }
    }

    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.keyboardDismissMode = .onDrag
    }

    private func setupSearchController() {
        searchController.searchResultsUpdater = self
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
    }

    private func setupKeyboardHandling() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    // MARK: - IBAction from Storyboard
    @IBAction func dismissSearch(withSender sender: UIBarButtonItem) {
        dismiss(animated: true)
    }

    // MARK: - Helper Methods
    private func updateEmptyState() {
        let isEmpty = viewModel.searchResults.isEmpty
        let isSearching = viewModel.isSearching

        // Show table when we have results (hide when empty and not searching)
        tableView.isHidden = isEmpty && !isSearching

        // Show empty state when not searching and no results
        emptyStateLabel.isHidden = isSearching || !isEmpty

        // Show loading ONLY when actively searching AND no results to display yet
        if isSearching && isEmpty {
            loadingIndicator.startAnimating()
        } else {
            loadingIndicator.stopAnimating()
        }
    }

    private func updateUI() {
        tableView.reloadData()
        updateEmptyState()
    }

    // MARK: - Keyboard Handling
    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return
        }

        let keyboardHeight = keyboardFrame.height
        tableView.contentInset.bottom = keyboardHeight
        tableView.verticalScrollIndicatorInsets.bottom = keyboardHeight

        // Move empty state label up so it stays above keyboard
        emptyLabelCenterYConstraint.constant = -(keyboardHeight / 2)

        // Animate the constraint change
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        tableView.contentInset.bottom = 0
        tableView.verticalScrollIndicatorInsets.bottom = 0

        // Reset empty state label to center
        emptyLabelCenterYConstraint.constant = 0

        // Animate the constraint change
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - UITableViewDataSource
extension CitySearchViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.searchResults.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: CitySearchCell.reuseIdentifier,
            for: indexPath
        ) as? CitySearchCell else {
            return UITableViewCell()
        }

        let city = viewModel.searchResults[indexPath.row]
        cell.configure(with: city)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension CitySearchViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let city = viewModel.searchResults[indexPath.row]

        // Deactivate search controller and dismiss keyboard first
        searchController.isActive = false
        searchController.searchBar.resignFirstResponder()

        // Dismiss search modal FIRST, then show detail in completion handler
        dismiss(animated: true) { [weak self] in
            self?.delegate?.didSelectCity(city)
        }
    }
}

// MARK: - UISearchResultsUpdating
extension CitySearchViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        guard let query = searchController.searchBar.text else { return }

        // Trigger search with debouncing (handled by ViewModel)
        // ViewModel will call onSearchComplete when done, which updates UI
        viewModel.search(query: query)

        // Immediately update UI to show loading state if we're starting a search
        if query.count >= 2 {
            updateEmptyState()
        }
    }
}
