//
//  MovieDetailInteractor.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

final class MovieDetailInteractor: MovieDetailInteractorInputProtocol {
    weak var presenter: MovieDetailInteractorOutputProtocol?
    private let networkManager: NetworkProtocol
    
    init(networkManager: NetworkProtocol = NetworkManager()) {
        self.networkManager = networkManager
    }
    
    func fetchAllMovieData(movieId: Int) async {
        do {
            async let detailTask: MovieDetailEntity = networkManager.fetch(endpoint: .movieDetail(id: movieId))
            async let videosTask: VideoResponse = networkManager.fetch(endpoint: .movieVideos(id: movieId))
            async let reviewsTask: PagedResponse<ReviewEntity> = networkManager.fetch(endpoint: .movieReviews(id: movieId, page: 1))
            
            let detail = try await detailTask
            let videos = (try? await videosTask)?.results ?? []
            let reviewsResponse = try? await reviewsTask
            let reviews = reviewsResponse?.results ?? []
            let totalReviews = reviewsResponse?.totalResults ?? reviews.count
            
            await MainActor.run {
                self.presenter?.didFetchMovieDetail(detail)
                self.presenter?.didFetchVideos(videos)
                self.presenter?.didFetchReviews(reviews, totalResults: totalReviews)
            }
        } catch {
            await MainActor.run {
                self.presenter?.didFail(with: error)
            }
        }
    }
}
