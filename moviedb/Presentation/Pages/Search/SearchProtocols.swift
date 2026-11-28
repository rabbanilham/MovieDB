//
//  SearchProtocols.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit

// MARK: - View Protocol
protocol SearchViewProtocol: AnyObject {
    var presenter: SearchPresenterProtocol? { get set }
    
    func showLoading()
    func hideLoading()
    func showMovies(_ movies: [MovieEntity])
    func appendMovies(_ movies: [MovieEntity])
    func showEmpty(query: String)
    func showError(message: String)
    func showPaginationLoading()
    func hidePaginationLoading()
}

// MARK: - Presenter Protocol
protocol SearchPresenterProtocol: AnyObject {
    var view: SearchViewProtocol? { get set }
    var interactor: SearchInteractorInputProtocol? { get set }
    var router: SearchRouterProtocol? { get set }
    
    var movies: [MovieEntity] { get }
    var hasMorePages: Bool { get }
    var currentQuery: String { get }
    
    func search(query: String)
    func loadMore()
    func didSelectMovie(at index: Int)
}

// MARK: - Interactor Input Protocol
protocol SearchInteractorInputProtocol: AnyObject {
    var presenter: SearchInteractorOutputProtocol? { get set }
    
    func searchMovies(query: String, page: Int) async
}

// MARK: - Interactor Output Protocol
protocol SearchInteractorOutputProtocol: AnyObject {
    func didSearchMovies(_ movies: [MovieEntity], page: Int, totalPages: Int)
    func didFailSearch(with error: Error, page: Int)
}

// MARK: - Router Protocol
protocol SearchRouterProtocol: AnyObject {
    static func createModule() -> UIViewController
    func navigateToDetail(movieId: Int)
}
