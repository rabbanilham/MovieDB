//
//  MovieDetailPresenter.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

final class MovieDetailPresenter: MovieDetailPresenterProtocol {
    weak var view: MovieDetailViewProtocol?
    var interactor: MovieDetailInteractorInputProtocol?
    var router: MovieDetailRouterProtocol?
    
    let movieId: Int
    private(set) var movieDetail: MovieDetailEntity?
    private(set) var trailerVideo: VideoEntity?
    private(set) var videos: [VideoEntity] = []
    private(set) var reviews: [ReviewEntity] = []
    private(set) var totalReviewsCount: Int = 0
    
    init(movieId: Int) {
        self.movieId = movieId
    }
    
    func viewDidLoad() {
        view?.showLoading()
        Task {
            await interactor?.fetchAllMovieData(movieId: movieId)
        }
    }
    
    func refresh() {
        Task {
            await interactor?.fetchAllMovieData(movieId: movieId)
        }
    }
    
    func didTapVideo(_ video: VideoEntity) {
        let title = movieDetail != nil ? "\(movieDetail!.title) - \(video.name)" : video.name
        router?.navigateToTrailerPlayer(videoKey: video.key, title: title)
    }
    
    func didTapWatchTrailer() {
        guard let trailer = trailerVideo ?? videos.first else { return }
        didTapVideo(trailer)
    }
    
    func didTapViewAllReviews() {
        router?.navigateToAllReviews(movieId: movieId, movieTitle: movieDetail?.title ?? "Reviews")
    }
    
    func didTapShare() {
        guard let movie = movieDetail else { return }
        var shareItems: [Any] = [movie.title]
        if let homepage = movie.homepage, let url = URL(string: homepage) {
            shareItems.append(url)
        } else if let trailer = trailerVideo, let trailerURL = trailer.youtubeWatchURL {
            shareItems.append(trailerURL)
        }
        router?.presentShareSheet(items: shareItems)
    }
}

extension MovieDetailPresenter: MovieDetailInteractorOutputProtocol {
    func didFetchMovieDetail(_ detail: MovieDetailEntity) {
        self.movieDetail = detail
        view?.hideLoading()
        view?.showMovieDetail(detail)
    }
    
    func didFetchVideos(_ videos: [VideoEntity]) {
        self.videos = videos
        // Prioritize official YouTube Trailer, then Teaser, then any YouTube video
        let bestVideo = videos.first(where: { $0.isTrailer && ($0.official ?? false) })
            ?? videos.first(where: { $0.isTrailer })
            ?? videos.first(where: { $0.isTeaser })
            ?? videos.first(where: { $0.isYouTube })
        
        self.trailerVideo = bestVideo
        view?.showVideos(videos)
    }
    
    func didFetchReviews(_ reviews: [ReviewEntity], totalResults: Int) {
        self.reviews = reviews
        self.totalReviewsCount = totalResults
        view?.showReviews(reviews, totalResults: totalResults)
    }
    
    func didFail(with error: Error) {
        view?.hideLoading()
        view?.showError(message: error.localizedDescription)
    }
}
