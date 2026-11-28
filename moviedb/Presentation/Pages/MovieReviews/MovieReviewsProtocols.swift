//
//  MovieReviewsProtocols.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit

// MARK: - View Protocol
protocol MovieReviewsViewProtocol: AnyObject {
    var presenter: MovieReviewsPresenterProtocol? { get set }
    
    func showLoading()
    func hideLoading()
    func showReviews(_ reviews: [ReviewEntity])
    func appendReviews(_ reviews: [ReviewEntity])
    func showEmpty()
    func showError(message: String)
    func showPaginationLoading()
    func hidePaginationLoading()
    func showPaginationError(message: String)
}

// MARK: - Presenter Protocol
protocol MovieReviewsPresenterProtocol: AnyObject {
    var view: MovieReviewsViewProtocol? { get set }
    var interactor: MovieReviewsInteractorInputProtocol? { get set }
    var router: MovieReviewsRouterProtocol? { get set }
    
    var movieId: Int { get }
    var movieTitle: String { get }
    var reviews: [ReviewEntity] { get }
    var hasMorePages: Bool { get }
    
    func viewDidLoad()
    func refresh()
    func loadMore()
}

// MARK: - Interactor Input Protocol
protocol MovieReviewsInteractorInputProtocol: AnyObject {
    var presenter: MovieReviewsInteractorOutputProtocol? { get set }
    
    func fetchReviews(movieId: Int, page: Int) async
}

// MARK: - Interactor Output Protocol
protocol MovieReviewsInteractorOutputProtocol: AnyObject {
    func didFetchReviews(_ reviews: [ReviewEntity], page: Int, totalPages: Int)
    func didFail(with error: Error, page: Int)
}

// MARK: - Router Protocol
protocol MovieReviewsRouterProtocol: AnyObject {
    static func createModule(movieId: Int, movieTitle: String) -> UIViewController
}
