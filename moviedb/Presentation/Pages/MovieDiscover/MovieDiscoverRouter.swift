//
//  MovieDiscoverRouter.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit

final class MovieDiscoverRouter: MovieDiscoverRouterProtocol {
    weak var viewController: UIViewController?
    
    static func createModule(genre: GenreEntity) -> UIViewController {
        let view = MovieDiscoverViewController()
        let interactor = MovieDiscoverInteractor()
        let presenter = MovieDiscoverPresenter(genre: genre)
        let router = MovieDiscoverRouter()
        
        view.presenter = presenter
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        interactor.presenter = presenter
        router.viewController = view
        
        return view
    }
    
    func navigateToDetail(movieId: Int) {
        let detailVC = MovieDetailRouter.createModule(movieId: movieId)
        viewController?.navigationController?.pushViewController(detailVC, animated: true)
    }
}
