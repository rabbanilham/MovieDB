//
//  SearchPresenter.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

final class SearchPresenter: SearchPresenterProtocol {
    weak var view: SearchViewProtocol?
    var interactor: SearchInteractorInputProtocol?
    var router: SearchRouterProtocol?
    
    private(set) var movies: [MovieEntity] = []
    private(set) var currentQuery: String = ""
    
    private var currentPage: Int = 1
    private var totalPages: Int = 1
    private var isLoading: Bool = false
    
    var hasMorePages: Bool {
        return currentPage < totalPages
    }
    
    func search(query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            movies = []
            currentQuery = ""
            view?.showMovies([])
            return
        }
        
        currentQuery = trimmed
        currentPage = 1
        isLoading = true
        view?.showLoading()
        
        Task {
            await interactor?.searchMovies(query: trimmed, page: 1)
        }
    }
    
    func loadMore() {
        guard !isLoading, hasMorePages, !currentQuery.isEmpty else { return }
        isLoading = true
        let nextPage = currentPage + 1
        view?.showPaginationLoading()
        
        Task {
            await interactor?.searchMovies(query: currentQuery, page: nextPage)
        }
    }
    
    func didSelectMovie(at index: Int) {
        guard index >= 0 && index < movies.count else { return }
        let movie = movies[index]
        router?.navigateToDetail(movieId: movie.id)
    }
}

extension SearchPresenter: SearchInteractorOutputProtocol {
    func didSearchMovies(_ movies: [MovieEntity], page: Int, totalPages: Int) {
        isLoading = false
        self.currentPage = page
        self.totalPages = totalPages
        
        view?.hideLoading()
        view?.hidePaginationLoading()
        
        if page == 1 {
            self.movies = movies
            if movies.isEmpty {
                view?.showEmpty(query: currentQuery)
            } else {
                view?.showMovies(movies)
            }
        } else {
            self.movies.append(contentsOf: movies)
            view?.appendMovies(movies)
        }
    }
    
    func didFailSearch(with error: Error, page: Int) {
        isLoading = false
        view?.hideLoading()
        view?.hidePaginationLoading()
        
        if page == 1 {
            view?.showError(message: error.localizedDescription)
        }
    }
}
