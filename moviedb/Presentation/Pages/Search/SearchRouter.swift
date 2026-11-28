//
//  SearchRouter.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit

final class SearchRouter: SearchRouterProtocol {
    weak var viewController: UIViewController?
    
    static func createModule() -> UIViewController {
        let view = SearchViewController()
        let interactor = SearchInteractor()
        let presenter = SearchPresenter()
        let router = SearchRouter()
        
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
