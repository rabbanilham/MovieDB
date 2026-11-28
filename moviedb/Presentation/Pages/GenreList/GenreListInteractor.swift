//
//  GenreListInteractor.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

final class GenreListInteractor: GenreListInteractorInputProtocol {
    weak var presenter: GenreListInteractorOutputProtocol?
    private let networkManager: NetworkProtocol
    
    init(networkManager: NetworkProtocol = NetworkManager()) {
        self.networkManager = networkManager
    }
    
    func fetchGenres() async {
        do {
            let response: GenreResponse = try await networkManager.fetch(endpoint: .movieGenres)
            await MainActor.run {
                self.presenter?.didFetchGenres(response.genres)
            }
        } catch {
            await MainActor.run {
                self.presenter?.didFail(with: error)
            }
        }
    }
}
