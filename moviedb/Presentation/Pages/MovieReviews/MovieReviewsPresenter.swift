//
//  MovieReviewsPresenter.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

final class MovieReviewsPresenter: MovieReviewsPresenterProtocol {
    weak var view: MovieReviewsViewProtocol?
    var interactor: MovieReviewsInteractorInputProtocol?
    var router: MovieReviewsRouterProtocol?
    
    let movieId: Int
    let movieTitle: String
    private(set) var reviews: [ReviewEntity] = []
    
    private var currentPage: Int = 1
    private var totalPages: Int = 1
    private var isLoading: Bool = false
    
    var hasMorePages: Bool {
        return currentPage < totalPages
    }
    
    init(movieId: Int, movieTitle: String) {
        self.movieId = movieId
        self.movieTitle = movieTitle
    }
    
    func viewDidLoad() {
        currentPage = 1
        isLoading = true
        view?.showLoading()
        Task {
            await interactor?.fetchReviews(movieId: movieId, page: 1)
        }
    }
    
    func refresh() {
        guard !isLoading else { return }
        currentPage = 1
        isLoading = true
        Task {
            await interactor?.fetchReviews(movieId: movieId, page: 1)
        }
    }
    
    func loadMore() {
        guard !isLoading, hasMorePages else { return }
        isLoading = true
        let nextPage = currentPage + 1
        view?.showPaginationLoading()
        Task {
            await interactor?.fetchReviews(movieId: movieId, page: nextPage)
        }
    }
}

extension MovieReviewsPresenter: MovieReviewsInteractorOutputProtocol {
    func didFetchReviews(_ reviews: [ReviewEntity], page: Int, totalPages: Int) {
        isLoading = false
        self.currentPage = page
        self.totalPages = totalPages
        
        view?.hideLoading()
        view?.hidePaginationLoading()
        
        if page == 1 {
            self.reviews = reviews
            if reviews.isEmpty {
                view?.showEmpty()
            } else {
                view?.showReviews(reviews)
            }
        } else {
            self.reviews.append(contentsOf: reviews)
            view?.appendReviews(reviews)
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
