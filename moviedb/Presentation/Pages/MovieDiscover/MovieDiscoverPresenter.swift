//
//  MovieDiscoverPresenter.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

final class MovieDiscoverPresenter: MovieDiscoverPresenterProtocol {
    weak var view: MovieDiscoverViewProtocol?
    var interactor: MovieDiscoverInteractorInputProtocol?
    var router: MovieDiscoverRouterProtocol?
    
    let genre: GenreEntity
    private(set) var movies: [MovieEntity] = []
    
    private var currentPage: Int = 1
    private var totalPages: Int = 1
    private var isLoading: Bool = false
    
    var hasMorePages: Bool {
        return currentPage < totalPages
    }
    
    init(genre: GenreEntity) {
        self.genre = genre
    }
    
    func viewDidLoad() {
        currentPage = 1
        isLoading = true
        view?.showLoading()
        Task {
            await interactor?.fetchMovies(genreId: genre.id, page: 1)
        }
    }
    
    func refresh() {
        guard !isLoading else { return }
        currentPage = 1
        isLoading = true
        Task {
            await interactor?.fetchMovies(genreId: genre.id, page: 1)
        }
    }
    
    func loadMore() {
        guard !isLoading, hasMorePages else { return }
        isLoading = true
        let nextPage = currentPage + 1
        view?.showPaginationLoading()
        Task {
            await interactor?.fetchMovies(genreId: genre.id, page: nextPage)
        }
    }
    
    func didSelectMovie(at index: Int) {
        guard index >= 0 && index < movies.count else { return }
        let movie = movies[index]
        router?.navigateToDetail(movieId: movie.id)
    }
}

extension MovieDiscoverPresenter: MovieDiscoverInteractorOutputProtocol {
    func didFetchMovies(_ movies: [MovieEntity], page: Int, totalPages: Int) {
        isLoading = false
        self.currentPage = page
        self.totalPages = totalPages
        
        view?.hideLoading()
        view?.hidePaginationLoading()
        
        if page == 1 {
            self.movies = movies
            if movies.isEmpty {
                view?.showEmpty()
            } else {
                view?.showMovies(movies)
            }
        } else {
            self.movies.append(contentsOf: movies)
            view?.appendMovies(movies)
        }
    }
    
    func didFail(with error: Error, page: Int) {
        isLoading = false
        view?.hideLoading()
        view?.hidePaginationLoading()
        
        if page == 1 {
            view?.showError(message: error.localizedDescription)
        } else {
            view?.showPaginationError(message: error.localizedDescription)
        }
    }
}
