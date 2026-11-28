//
//  MovieDiscoverTests.swift
//  moviedbTests
//
//  Created by Bagas on 27/11/26.
//

import XCTest
@testable import moviedb

final class MovieDiscoverTests: XCTestCase {
    
    private final class MockView: MovieDiscoverViewProtocol {
        var presenter: MovieDiscoverPresenterProtocol?
        var didCallShowLoading = false
        var didCallHideLoading = false
        var receivedMovies: [MovieEntity]?
        var appendedMovies: [MovieEntity]?
        var didCallShowEmpty = false
        var receivedError: String?
        var paginationLoading = false
        var receivedPaginationError: String?
        
        func showLoading() { didCallShowLoading = true }
        func hideLoading() { didCallHideLoading = true }
        func showMovies(_ movies: [MovieEntity]) { receivedMovies = movies }
        func appendMovies(_ movies: [MovieEntity]) { appendedMovies = movies }
        func showEmpty() { didCallShowEmpty = true }
        func showError(message: String) { receivedError = message }
        func showPaginationLoading() { paginationLoading = true }
        func hidePaginationLoading() { paginationLoading = false }
        func showPaginationError(message: String) { receivedPaginationError = message }
    }
    
    private final class MockRouter: MovieDiscoverRouterProtocol {
        var navigatedMovieId: Int?
        static func createModule(genre: GenreEntity) -> UIViewController { UIViewController() }
        func navigateToDetail(movieId: Int) { navigatedMovieId = movieId }
    }
    
    private final class MockInteractor: MovieDiscoverInteractorInputProtocol {
        weak var presenter: MovieDiscoverInteractorOutputProtocol?
        var pageRequested: Int?
        
        func fetchMovies(genreId: Int, page: Int) async {
            pageRequested = page
            if page == 1 {
                let m1 = MovieEntity(id: 1, title: "Movie 1", originalTitle: nil, overview: nil, posterPath: nil, backdropPath: nil, releaseDate: nil, voteAverage: 7.5, voteCount: 10, genreIds: [genreId], popularity: 100)
                presenter?.didFetchMovies([m1], page: 1, totalPages: 2)
            } else if page == 2 {
                let m2 = MovieEntity(id: 2, title: "Movie 2", originalTitle: nil, overview: nil, posterPath: nil, backdropPath: nil, releaseDate: nil, voteAverage: 8.0, voteCount: 20, genreIds: [genreId], popularity: 120)
                presenter?.didFetchMovies([m2], page: 2, totalPages: 2)
            }
        }
    }
    
    func testDiscoverInitialLoadAndEndlessScrolling() async {
        let genre = GenreEntity(id: 28, name: "Action")
        let view = MockView()
        let interactor = MockInteractor()
        let router = MockRouter()
        let presenter = MovieDiscoverPresenter(genre: genre)
        
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        interactor.presenter = presenter
        
        // Page 1 initial load
        presenter.viewDidLoad()
        XCTAssertTrue(view.didCallShowLoading)
        
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        XCTAssertEqual(presenter.movies.count, 1)
        XCTAssertEqual(view.receivedMovies?.first?.title, "Movie 1")
        XCTAssertTrue(presenter.hasMorePages)
        
        // Endless scrolling: load next page
        presenter.loadMore()
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        XCTAssertEqual(interactor.pageRequested, 2)
        XCTAssertEqual(presenter.movies.count, 2)
        XCTAssertEqual(view.appendedMovies?.first?.title, "Movie 2")
        XCTAssertFalse(presenter.hasMorePages)
        
        // Navigation on tap
        presenter.didSelectMovie(at: 1)
        XCTAssertEqual(router.navigatedMovieId, 2)
    }
}
