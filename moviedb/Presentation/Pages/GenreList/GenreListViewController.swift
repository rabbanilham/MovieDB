//
//  GenreListViewController.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit
import SnapKit

final class GenreListViewController: UIViewController {
    var presenter: GenreListPresenterProtocol?
    
    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.backgroundColor = .systemGroupedBackground
        tv.delegate = self
        tv.dataSource = self
        tv.alwaysBounceVertical = true
        tv.topEdgeEffect.style = .soft
        tv.rowHeight = 52
        tv.register(GenreCell.self, forCellReuseIdentifier: GenreCell.reuseIdentifier)
        return tv
    }()
    
    private let refreshControl = UIRefreshControl()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.color = .systemRed
        return indicator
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
        title = "Genres"
        view.backgroundColor = .systemGroupedBackground
        navigationController?.navigationBar.prefersLargeTitles = true
        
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

// MARK: - GenreListViewProtocol
extension GenreListViewController: GenreListViewProtocol {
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
    
    func showGenres(_ genres: [GenreEntity]) {
        stateView.isHidden = true
        tableView.reloadData()
    }
    
    func showError(message: String) {
        stateView.showError(message: message) { [weak self] in
            self?.presenter?.viewDidLoad()
        }
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension GenreListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return presenter?.genres.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: GenreCell.reuseIdentifier, for: indexPath) as? GenreCell,
              let genre = presenter?.genres[indexPath.row] else {
            return UITableViewCell()
        }
        cell.configure(with: genre)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        presenter?.didSelectGenre(at: indexPath.row)
    }
}
