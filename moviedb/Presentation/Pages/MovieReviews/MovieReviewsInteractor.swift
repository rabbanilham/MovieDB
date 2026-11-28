//
//  MovieReviewsInteractor.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

final class MovieReviewsInteractor: MovieReviewsInteractorInputProtocol {
    weak var presenter: MovieReviewsInteractorOutputProtocol?
    private let networkManager: NetworkProtocol
    
    init(networkManager: NetworkProtocol = NetworkManager()) {
        self.networkManager = networkManager
    }
    
    func fetchReviews(movieId: Int, page: Int) async {
        do {
            let response: PagedResponse<ReviewEntity> = try await networkManager.fetch(
                endpoint: .movieReviews(id: movieId, page: page)
            )
            await MainActor.run {
                self.presenter?.didFetchReviews(response.results, page: response.page, totalPages: response.totalPages)
            }
        } catch {
            await MainActor.run {
                self.presenter?.didFail(with: error, page: page)
            }
        }
    }
}
