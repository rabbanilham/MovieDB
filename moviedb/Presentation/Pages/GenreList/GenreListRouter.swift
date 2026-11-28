//
//  GenreListRouter.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit

final class GenreListRouter: GenreListRouterProtocol {
    weak var viewController: UIViewController?
    
    static func createModule() -> UIViewController {
        let view = GenreListViewController()
        let interactor = GenreListInteractor()
        let presenter = GenreListPresenter()
        let router = GenreListRouter()
        
        view.presenter = presenter
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        interactor.presenter = presenter
        router.viewController = view
        
        return view
    }
    
    func navigateToDiscover(genre: GenreEntity) {
        let discoverVC = MovieDiscoverRouter.createModule(genre: genre)
        viewController?.navigationController?.pushViewController(discoverVC, animated: true)
    }
}
