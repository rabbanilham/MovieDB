//
//  GenreListPresenter.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

final class GenreListPresenter: GenreListPresenterProtocol {
    weak var view: GenreListViewProtocol?
    var interactor: GenreListInteractorInputProtocol?
    var router: GenreListRouterProtocol?
    
    private(set) var genres: [GenreEntity] = []
    
    func viewDidLoad() {
        view?.showLoading()
        Task {
            await interactor?.fetchGenres()
        }
    }
    
    func refresh() {
        Task {
            await interactor?.fetchGenres()
        }
    }
    
    func didSelectGenre(at index: Int) {
        guard index >= 0 && index < genres.count else { return }
        let selected = genres[index]
        router?.navigateToDiscover(genre: selected)
    }
}

extension GenreListPresenter: GenreListInteractorOutputProtocol {
    func didFetchGenres(_ genres: [GenreEntity]) {
        self.genres = genres
        view?.hideLoading()
        view?.showGenres(genres)
    }
    
    func didFail(with error: Error) {
        view?.hideLoading()
        view?.showError(message: error.localizedDescription)
    }
}
