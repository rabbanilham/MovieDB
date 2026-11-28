//
//  MovieReviewsViewController.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit
import SnapKit

final class MovieReviewsViewController: UIViewController {
    var presenter: MovieReviewsPresenterProtocol?
    
    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.backgroundColor = .systemGroupedBackground
        tv.separatorStyle = .none
        tv.delegate = self
        tv.dataSource = self
        tv.register(ReviewCardCell.self, forCellReuseIdentifier: ReviewCardCell.reuseIdentifier)
        tv.estimatedRowHeight = 160
        tv.rowHeight = UITableView.automaticDimension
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
    
    private var expandedReviewIDs = Set<String>()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        presenter?.viewDidLoad()
    }
    
    private func setupUI() {
        title = "Reviews"
        view.backgroundColor = .systemGroupedBackground
        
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
        expandedReviewIDs.removeAll()
        presenter?.refresh()
    }
}

// MARK: - MovieReviewsViewProtocol
extension MovieReviewsViewController: MovieReviewsViewProtocol {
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
    
    func showReviews(_ reviews: [ReviewEntity]) {
        stateView.isHidden = true
        tableView.reloadData()
    }
    
    func appendReviews(_ reviews: [ReviewEntity]) {
        tableView.reloadData()
    }
    
    func showEmpty() {
        stateView.showEmpty(
            title: "No Reviews Yet",
            message: "There are currently no user reviews for \(presenter?.movieTitle ?? "this movie")."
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
        let banner = UIAlertController(title: "Couldn't load more reviews", message: message, preferredStyle: .alert)
        banner.addAction(UIAlertAction(title: "Retry", style: .default, handler: { [weak self] _ in
            self?.presenter?.loadMore()
        }))
        banner.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
        present(banner, animated: true)
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension MovieReviewsViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return presenter?.reviews.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: ReviewCardCell.reuseIdentifier, for: indexPath) as? ReviewCardCell,
              let review = presenter?.reviews[indexPath.row] else {
            return UITableViewCell()
        }
        
        let isExpanded = expandedReviewIDs.contains(review.id)
        cell.configure(with: review, isExpanded: isExpanded) { [weak self, weak tableView, weak cell] in
            guard let self = self, let tableView = tableView, let cell = cell else { return }
            if self.expandedReviewIDs.contains(review.id) {
                self.expandedReviewIDs.remove(review.id)
            } else {
                self.expandedReviewIDs.insert(review.id)
            }
            let isNowExpanded = self.expandedReviewIDs.contains(review.id)
            tableView.performBatchUpdates({
                cell.setExpanded(isNowExpanded)
            }, completion: nil)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        guard let total = presenter?.reviews.count, total > 0 else { return }
        // Endless scrolling threshold
        if indexPath.row >= total - 2 && (presenter?.hasMorePages ?? false) {
            presenter?.loadMore()
        }
    }
}
