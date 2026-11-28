//
//  MovieDiscoverProtocols.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit

// MARK: - View Protocol
protocol MovieDiscoverViewProtocol: AnyObject {
    var presenter: MovieDiscoverPresenterProtocol? { get set }
    
    func showLoading()
    func hideLoading()
    func showMovies(_ movies: [MovieEntity])
    func appendMovies(_ movies: [MovieEntity])
    func showEmpty()
    func showError(message: String)
    func showPaginationLoading()
    func hidePaginationLoading()
    func showPaginationError(message: String)
}

// MARK: - Presenter Protocol
protocol MovieDiscoverPresenterProtocol: AnyObject {
    var view: MovieDiscoverViewProtocol? { get set }
    var interactor: MovieDiscoverInteractorInputProtocol? { get set }
    var router: MovieDiscoverRouterProtocol? { get set }
    
    var genre: GenreEntity { get }
    var movies: [MovieEntity] { get }
    var hasMorePages: Bool { get }
    
    func viewDidLoad()
    func refresh()
    func loadMore()
    func didSelectMovie(at index: Int)
}

// MARK: - Interactor Input Protocol
protocol MovieDiscoverInteractorInputProtocol: AnyObject {
    var presenter: MovieDiscoverInteractorOutputProtocol? { get set }
    
    func fetchMovies(genreId: Int, page: Int) async
}

// MARK: - Interactor Output Protocol
protocol MovieDiscoverInteractorOutputProtocol: AnyObject {
    func didFetchMovies(_ movies: [MovieEntity], page: Int, totalPages: Int)
    func didFail(with error: Error, page: Int)
}

// MARK: - Router Protocol
protocol MovieDiscoverRouterProtocol: AnyObject {
    static func createModule(genre: GenreEntity) -> UIViewController
    func navigateToDetail(movieId: Int)
}
