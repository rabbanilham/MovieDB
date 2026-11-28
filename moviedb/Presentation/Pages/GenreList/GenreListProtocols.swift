//
//  GenreListProtocols.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit

// MARK: - View Protocol
protocol GenreListViewProtocol: AnyObject {
    var presenter: GenreListPresenterProtocol? { get set }
    
    func showLoading()
    func hideLoading()
    func showGenres(_ genres: [GenreEntity])
    func showError(message: String)
}

// MARK: - Presenter Protocol
protocol GenreListPresenterProtocol: AnyObject {
    var view: GenreListViewProtocol? { get set }
    var interactor: GenreListInteractorInputProtocol? { get set }
    var router: GenreListRouterProtocol? { get set }
    
    var genres: [GenreEntity] { get }
    
    func viewDidLoad()
    func refresh()
    func didSelectGenre(at index: Int)
}

// MARK: - Interactor Input Protocol
protocol GenreListInteractorInputProtocol: AnyObject {
    var presenter: GenreListInteractorOutputProtocol? { get set }
    
    func fetchGenres() async
}

// MARK: - Interactor Output Protocol
protocol GenreListInteractorOutputProtocol: AnyObject {
    func didFetchGenres(_ genres: [GenreEntity])
    func didFail(with error: Error)
}

// MARK: - Router Protocol
protocol GenreListRouterProtocol: AnyObject {
    static func createModule() -> UIViewController
    func navigateToDiscover(genre: GenreEntity)
}
