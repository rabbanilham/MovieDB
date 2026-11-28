//
//  MovieReviewsRouter.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit

final class MovieReviewsRouter: MovieReviewsRouterProtocol {
    weak var viewController: UIViewController?
    
    static func createModule(movieId: Int, movieTitle: String) -> UIViewController {
        let view = MovieReviewsViewController()
        let interactor = MovieReviewsInteractor()
        let presenter = MovieReviewsPresenter(movieId: movieId, movieTitle: movieTitle)
        let router = MovieReviewsRouter()
        
        view.presenter = presenter
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        interactor.presenter = presenter
        router.viewController = view
        
        return view
    }
}
