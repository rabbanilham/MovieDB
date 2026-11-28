//
//  SearchInteractor.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

final class SearchInteractor: SearchInteractorInputProtocol {
    weak var presenter: SearchInteractorOutputProtocol?
    private let networkManager: NetworkProtocol
    
    init(networkManager: NetworkProtocol = NetworkManager()) {
        self.networkManager = networkManager
    }
    
    func searchMovies(query: String, page: Int) async {
        do {
            let response: PagedResponse<MovieEntity> = try await networkManager.fetch(
                endpoint: .searchMovies(query: query, page: page)
            )
            await MainActor.run {
                self.presenter?.didSearchMovies(response.results, page: response.page, totalPages: response.totalPages)
            }
        } catch {
            await MainActor.run {
                self.presenter?.didFailSearch(with: error, page: page)
            }
        }
    }
}
