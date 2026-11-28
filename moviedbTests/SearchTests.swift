//
//  SearchTests.swift
//  moviedbTests
//
//  Created by Bagas on 27/11/26.
//

import XCTest
@testable import moviedb

final class SearchTests: XCTestCase {
    
    private final class MockView: SearchViewProtocol {
        var presenter: SearchPresenterProtocol?
        var didCallShowLoading = false
        var didCallHideLoading = false
        var receivedMovies: [MovieEntity]?
        var appendedMovies: [MovieEntity]?
        var emptyQuery: String?
        var receivedError: String?
        var paginationLoading = false
        
        func showLoading() { didCallShowLoading = true }
        func hideLoading() { didCallHideLoading = true }
        func showMovies(_ movies: [MovieEntity]) { receivedMovies = movies }
        func appendMovies(_ movies: [MovieEntity]) { appendedMovies = movies }
        func showEmpty(query: String) { emptyQuery = query }
        func showError(message: String) { receivedError = message }
        func showPaginationLoading() { paginationLoading = true }
        func hidePaginationLoading() { paginationLoading = false }
    }
    
    private final class MockRouter: SearchRouterProtocol {
        var navigatedMovieId: Int?
        static func createModule() -> UIViewController { UIViewController() }
        func navigateToDetail(movieId: Int) { navigatedMovieId = movieId }
    }
    
    private final class MockInteractor: SearchInteractorInputProtocol {
        weak var presenter: SearchInteractorOutputProtocol?
        
        func searchMovies(query: String, page: Int) async {
            if query == "empty" {
                presenter?.didSearchMovies([], page: 1, totalPages: 1)
            } else {
                let m = MovieEntity(id: 42, title: "The Matrix", originalTitle: nil, overview: nil, posterPath: nil, backdropPath: nil, releaseDate: nil, voteAverage: 8.7, voteCount: 15000, genreIds: [28], popularity: 80)
                presenter?.didSearchMovies([m], page: page, totalPages: 2)
            }
        }
    }
    
    func testSearchWithResultsAndPagination() async {
        let view = MockView()
        let interactor = MockInteractor()
        let router = MockRouter()
        let presenter = SearchPresenter()
        
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        interactor.presenter = presenter
        
        presenter.search(query: "Matrix")
        XCTAssertTrue(view.didCallShowLoading)
        
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        XCTAssertEqual(presenter.movies.count, 1)
        XCTAssertEqual(view.receivedMovies?.first?.title, "The Matrix")
        
        // Navigation on select
        presenter.didSelectMovie(at: 0)
        XCTAssertEqual(router.navigatedMovieId, 42)
    }
    
    func testSearchEmptyResults() async {
        let view = MockView()
        let interactor = MockInteractor()
        let presenter = SearchPresenter()
        
        presenter.view = view
        presenter.interactor = interactor
        interactor.presenter = presenter
        
        presenter.search(query: "empty")
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        XCTAssertEqual(view.emptyQuery, "empty")
        XCTAssertEqual(presenter.movies.count, 0)
    }
}
