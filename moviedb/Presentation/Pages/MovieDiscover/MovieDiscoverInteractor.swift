//
//  MovieDiscoverInteractor.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

final class MovieDiscoverInteractor: MovieDiscoverInteractorInputProtocol {
    weak var presenter: MovieDiscoverInteractorOutputProtocol?
    private let networkManager: NetworkProtocol
    
    init(networkManager: NetworkProtocol = NetworkManager()) {
        self.networkManager = networkManager
    }
    
    func fetchMovies(genreId: Int, page: Int) async {
        do {
            let response: PagedResponse<MovieEntity> = try await networkManager.fetch(
                endpoint: .discoverMovies(genreId: genreId, page: page)
            )
            await MainActor.run {
                self.presenter?.didFetchMovies(response.results, page: response.page, totalPages: response.totalPages)
            }
        } catch {
            await MainActor.run {
                self.presenter?.didFail(with: error, page: page)
            }
        }
    }
}
