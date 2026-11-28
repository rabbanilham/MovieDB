//
//  MovieDetailRouter.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit

final class MovieDetailRouter: MovieDetailRouterProtocol {
    weak var viewController: UIViewController?
    
    static func createModule(movieId: Int) -> UIViewController {
        let view = MovieDetailViewController()
        let interactor = MovieDetailInteractor()
        let presenter = MovieDetailPresenter(movieId: movieId)
        let router = MovieDetailRouter()
        
        view.presenter = presenter
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        interactor.presenter = presenter
        router.viewController = view
        
        return view
    }
    
    func navigateToTrailerPlayer(videoKey: String, title: String) {
        let playerVC = TrailerPlayerViewController(videoKey: videoKey, videoTitle: title)
        let nav = UINavigationController(rootViewController: playerVC)
        nav.modalPresentationStyle = .fullScreen
        viewController?.present(nav, animated: true)
    }
    
    func navigateToAllReviews(movieId: Int, movieTitle: String) {
        let reviewsVC = MovieReviewsRouter.createModule(movieId: movieId, movieTitle: movieTitle)
        viewController?.navigationController?.pushViewController(reviewsVC, animated: true)
    }
    
    func presentShareSheet(items: [Any]) {
        let activityVC = UIActivityViewController(activityItems: items, applicationActivities: nil)
        viewController?.present(activityVC, animated: true)
    }
}
