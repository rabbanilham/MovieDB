//
//  MovieDiscoverViewController.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit
import SnapKit

final class MovieDiscoverViewController: UIViewController {
    var presenter: MovieDiscoverPresenterProtocol?
    
    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.backgroundColor = .systemGroupedBackground
        tv.separatorStyle = .none
        tv.delegate = self
        tv.dataSource = self
        tv.register(MovieCardCell.self, forCellReuseIdentifier: MovieCardCell.reuseIdentifier)
        tv.rowHeight = 152
        tv.estimatedRowHeight = 152
        tv.topEdgeEffect.style = .soft
        return tv
    }()
    
    private let refreshControl = UIRefreshControl()
    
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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        presenter?.viewDidLoad()
    }
    
    private func setupUI() {
        title = presenter?.genre.name ?? "Discover"
        view.backgroundColor = .systemGroupedBackground
        navigationItem.largeTitleDisplayMode = .always
        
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
        
        refreshControl.addTarget(self, action: #selector(didPullToRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }
    
    @objc private func didPullToRefresh() {
        presenter?.refresh()
    }
}

// MARK: - MovieDiscoverViewProtocol
extension MovieDiscoverViewController: MovieDiscoverViewProtocol {
    func showLoading() {
        stateView.isHidden = true
        if !refreshControl.isRefreshing {
            activityIndicator.startAnimating()
        }
    }
    
    func hideLoading() {
        activityIndicator.stopAnimating()
        refreshControl.endRefreshing()
    }
    
    func showMovies(_ movies: [MovieEntity]) {
        stateView.isHidden = true
        tableView.reloadData()
    }
    
    func appendMovies(_ movies: [MovieEntity]) {
        tableView.reloadData()
    }
    
    func showEmpty() {
        stateView.showEmpty(
            title: "No Movies Found",
            message: "There are currently no movies available for the \(presenter?.genre.name ?? "") genre."
        )
    }
    
    func showError(message: String) {
        stateView.showError(message: message) { [weak self] in
            self?.presenter?.viewDidLoad()
        }
    }
    
    func showPaginationLoading() {
        tableView.tableFooterView = paginationFooter
    }
    
    func hidePaginationLoading() {
        tableView.tableFooterView = nil
    }
    
    func showPaginationError(message: String) {
        hidePaginationLoading()
        // Provide user feedback without destroying the current list
        let banner = UIAlertController(title: "Couldn't load more movies", message: message, preferredStyle: .alert)
        banner.addAction(UIAlertAction(title: "Retry", style: .default, handler: { [weak self] _ in
            self?.presenter?.loadMore()
        }))
        banner.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
        present(banner, animated: true)
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension MovieDiscoverViewController: UITableViewDataSource, UITableViewDelegate {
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
        // Endless scrolling threshold: trigger loadMore when reaching last 3 rows
        if indexPath.row >= total - 3 && (presenter?.hasMorePages ?? false) {
            presenter?.loadMore()
        }
    }
}
