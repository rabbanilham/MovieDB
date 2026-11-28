//
//  SearchViewController.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit
import SnapKit

final class SearchViewController: UIViewController {
    var presenter: SearchPresenterProtocol?
    
    private lazy var searchController: UISearchController = {
        let sc = UISearchController(searchResultsController: nil)
        sc.searchResultsUpdater = self
        sc.obscuresBackgroundDuringPresentation = false
        sc.searchBar.placeholder = "Search movies by title..."
        sc.searchBar.delegate = self
        return sc
    }()
    
    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.backgroundColor = .systemGroupedBackground
        tv.separatorStyle = .none
        tv.delegate = self
        tv.dataSource = self
        tv.register(MovieCardCell.self, forCellReuseIdentifier: MovieCardCell.reuseIdentifier)
        tv.rowHeight = 152
        tv.estimatedRowHeight = 152
        return tv
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.color = .systemRed
        return indicator
    }()
    
    private lazy var paginationFooter: UIView = {
        let footer = UIView(frame: CGRect(x: 0, y: 0, width: view.bounds.width, height: 60))
        let spinner = UIActivityIndicatorView(style: .medium)
        spinner.color = .systemRed
        spinner.startAnimating()
        footer.addSubview(spinner)
        spinner.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        return footer
    }()
    
    private lazy var stateView: StateView = {
        let view = StateView()
        view.isHidden = true
        return view
    }()
    
    private var searchDebounceTimer: Timer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        title = "Search"
        view.backgroundColor = .systemGroupedBackground
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
        
        view.addSubviews(tableView, activityIndicator, stateView)
        
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        activityIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        stateView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        stateView.showEmpty(
            title: "Discover Millions of Movies",
            message: "Type a title in the search bar above to start searching."
        )
    }
}

// MARK: - SearchViewProtocol
extension SearchViewController: SearchViewProtocol {
    func showLoading() {
        stateView.isHidden = true
        activityIndicator.startAnimating()
    }
    
    func hideLoading() {
        activityIndicator.stopAnimating()
    }
    
    func showMovies(_ movies: [MovieEntity]) {
        stateView.isHidden = true
        tableView.reloadData()
    }
    
    func appendMovies(_ movies: [MovieEntity]) {
        tableView.reloadData()
    }
    
    func showEmpty(query: String) {
        stateView.showEmpty(
            title: "No Results Found",
            message: "We couldn't find any movies matching \"\(query)\"."
        )
        tableView.reloadData()
    }
    
    func showError(message: String) {
        stateView.showError(message: message) { [weak self] in
            guard let self = self else { return }
            self.presenter?.search(query: self.presenter?.currentQuery ?? "")
        }
    }
    
    func showPaginationLoading() {
        tableView.tableFooterView = paginationFooter
    }
    
    func hidePaginationLoading() {
        tableView.tableFooterView = nil
    }
}

// MARK: - UISearchResultsUpdating & UISearchBarDelegate
extension SearchViewController: UISearchResultsUpdating, UISearchBarDelegate {
    func updateSearchResults(for searchController: UISearchController) {
        let text = searchController.searchBar.text ?? ""
        searchDebounceTimer?.invalidate()
        searchDebounceTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: false) { [weak self] _ in
            self?.presenter?.search(query: text)
        }
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchDebounceTimer?.invalidate()
        if let text = searchBar.text {
            presenter?.search(query: text)
        }
        searchBar.resignFirstResponder()
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchDebounceTimer?.invalidate()
        presenter?.search(query: "")
        stateView.showEmpty(
            title: "Discover Millions of Movies",
            message: "Type a title in the search bar above to start searching."
        )
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension SearchViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return presenter?.movies.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: MovieCardCell.reuseIdentifier, for: indexPath) as? MovieCardCell,
              let movie = presenter?.movies[indexPath.row] else {
            return UITableViewCell()
        }
        cell.configure(with: movie)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        presenter?.didSelectMovie(at: indexPath.row)
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        guard let total = presenter?.movies.count, total > 0 else { return }
        if indexPath.row >= total - 3 && (presenter?.hasMorePages ?? false) {
            presenter?.loadMore()
        }
    }
}
