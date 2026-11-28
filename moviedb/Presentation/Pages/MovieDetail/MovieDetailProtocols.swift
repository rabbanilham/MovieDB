//
//  MovieDetailProtocols.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit

// MARK: - View Protocol
protocol MovieDetailViewProtocol: AnyObject {
    var presenter: MovieDetailPresenterProtocol? { get set }
    
    func showLoading()
    func hideLoading()
    func showMovieDetail(_ detail: MovieDetailEntity)
    func showVideos(_ videos: [VideoEntity])
    func showTrailer(video: VideoEntity?)
    func showReviews(_ reviews: [ReviewEntity], totalResults: Int)
    func showError(message: String)
}

extension MovieDetailViewProtocol {
    func showTrailer(video: VideoEntity?) {
        showVideos(video != nil ? [video!] : [])
    }
}

// MARK: - Presenter Protocol
protocol MovieDetailPresenterProtocol: AnyObject {
    var view: MovieDetailViewProtocol? { get set }
    var interactor: MovieDetailInteractorInputProtocol? { get set }
    var router: MovieDetailRouterProtocol? { get set }
    
    var movieId: Int { get }
    var movieDetail: MovieDetailEntity? { get }
    var trailerVideo: VideoEntity? { get }
    var videos: [VideoEntity] { get }
    var reviews: [ReviewEntity] { get }
    var totalReviewsCount: Int { get }
    
    func viewDidLoad()
    func refresh()
    func didTapVideo(_ video: VideoEntity)
    func didTapWatchTrailer()
    func didTapViewAllReviews()
    func didTapShare()
}

// MARK: - Interactor Input Protocol
protocol MovieDetailInteractorInputProtocol: AnyObject {
    var presenter: MovieDetailInteractorOutputProtocol? { get set }
    
    func fetchAllMovieData(movieId: Int) async
}

// MARK: - Interactor Output Protocol
protocol MovieDetailInteractorOutputProtocol: AnyObject {
    func didFetchMovieDetail(_ detail: MovieDetailEntity)
    func didFetchVideos(_ videos: [VideoEntity])
    func didFetchReviews(_ reviews: [ReviewEntity], totalResults: Int)
    func didFail(with error: Error)
}

// MARK: - Router Protocol
protocol MovieDetailRouterProtocol: AnyObject {
    static func createModule(movieId: Int) -> UIViewController
    func navigateToTrailerPlayer(videoKey: String, title: String)
    func navigateToAllReviews(movieId: Int, movieTitle: String)
    func presentShareSheet(items: [Any])
}
