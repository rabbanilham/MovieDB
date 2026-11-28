//
//  MovieDetailTests.swift
//  moviedbTests
//
//  Created by Bagas on 27/11/26.
//

import XCTest
@testable import moviedb

final class MovieDetailTests: XCTestCase {
    
    private final class MockView: MovieDetailViewProtocol {
        var presenter: MovieDetailPresenterProtocol?
        var didCallShowLoading = false
        var didCallHideLoading = false
        var detail: MovieDetailEntity?
        var trailerVideo: VideoEntity?
        var videos: [VideoEntity]?
        var reviews: [ReviewEntity]?
        var totalReviewsCount: Int?
        var receivedError: String?
        
        func showLoading() { didCallShowLoading = true }
        func hideLoading() { didCallHideLoading = true }
        func showMovieDetail(_ detail: MovieDetailEntity) { self.detail = detail }
        func showVideos(_ videos: [VideoEntity]) {
            self.videos = videos
            self.trailerVideo = videos.first(where: { $0.isTrailer && ($0.official ?? false) })
                ?? videos.first(where: { $0.isTrailer })
                ?? videos.first
        }
        func showTrailer(video: VideoEntity?) { self.trailerVideo = video }
        func showReviews(_ reviews: [ReviewEntity], totalResults: Int) {
            self.reviews = reviews
            self.totalReviewsCount = totalResults
        }
        func showError(message: String) { receivedError = message }
    }
    
    private final class MockRouter: MovieDetailRouterProtocol {
        var openedTrailerKey: String?
        var navigatedReviewsMovieId: Int?
        var sharedItems: [Any]?
        
        static func createModule(movieId: Int) -> UIViewController { UIViewController() }
        func navigateToTrailerPlayer(videoKey: String, title: String) { openedTrailerKey = videoKey }
        func navigateToAllReviews(movieId: Int, movieTitle: String) { navigatedReviewsMovieId = movieId }
        func presentShareSheet(items: [Any]) { sharedItems = items }
    }
    
    private final class MockInteractor: MovieDetailInteractorInputProtocol {
        weak var presenter: MovieDetailInteractorOutputProtocol?
        
        func fetchAllMovieData(movieId: Int) async {
            let detail = MovieDetailEntity(
                id: movieId,
                title: "Dune: Part Two",
                originalTitle: nil,
                tagline: "Long live the fighters",
                overview: "Paul Atreides unites with Chani...",
                posterPath: "/poster.jpg",
                backdropPath: "/backdrop.jpg",
                releaseDate: "2024-03-01",
                runtime: 166,
                voteAverage: 8.3,
                voteCount: 4500,
                status: "Released",
                budget: 190000000,
                revenue: 711000000,
                genres: [GenreEntity(id: 878, name: "Science Fiction")],
                originalLanguage: "en",
                homepage: "https://www.dunemovie.com"
            )
            
            let videos = [
                VideoEntity(id: "v1", key: "clip123", name: "Behind The Scenes", site: "YouTube", type: "Clip", official: false),
                VideoEntity(id: "v2", key: "trailer456", name: "Official Trailer 3", site: "YouTube", type: "Trailer", official: true)
            ]
            
            let reviews = [
                ReviewEntity(id: "r1", author: "Critic", content: "Epic cinema experience.", createdAt: "2024-03-02", updatedAt: nil, url: nil, authorDetails: nil)
            ]
            
            presenter?.didFetchMovieDetail(detail)
            presenter?.didFetchVideos(videos)
            presenter?.didFetchReviews(reviews, totalResults: 1)
        }
    }
    
    @MainActor
    func testMovieDetailPresenterDataBindingAndActions() async {
        let view = MockView()
        let interactor = MockInteractor()
        let router = MockRouter()
        let presenter = MovieDetailPresenter(movieId: 693134)
        
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        interactor.presenter = presenter
        
        presenter.viewDidLoad()
        XCTAssertTrue(view.didCallShowLoading)
        
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        // Verify detail populated
        XCTAssertEqual(view.detail?.title, "Dune: Part Two")
        // Verify videos populated
        XCTAssertEqual(view.videos?.count, 2)
        XCTAssertEqual(presenter.videos.count, 2)
        // Verify best trailer is selected (Official Trailer prioritized over Clip)
        XCTAssertEqual(view.trailerVideo?.key, "trailer456")
        // Verify reviews populated
        XCTAssertEqual(view.reviews?.count, 1)
        
        // Verify action: Watch Trailer
        presenter.didTapWatchTrailer()
        XCTAssertEqual(router.openedTrailerKey, "trailer456")
        
        // Verify action: Tap specific Video
        let clipVideo = view.videos![0]
        presenter.didTapVideo(clipVideo)
        XCTAssertEqual(router.openedTrailerKey, "clip123")
        
        // Verify action: View All Reviews
        presenter.didTapViewAllReviews()
        XCTAssertEqual(router.navigatedReviewsMovieId, 693134)
        
        // Verify action: Share
        presenter.didTapShare()
        XCTAssertNotNil(router.sharedItems)
        XCTAssertFalse(router.sharedItems!.isEmpty)
    }
    
    @MainActor
    func testMovieDetailViewControllerNavigationBarTitleBehavior() {
        let vc = MovieDetailViewController()
        _ = vc.view
        
        let detail = MovieDetailEntity(
            id: 1,
            title: "Inception",
            originalTitle: nil,
            tagline: nil,
            overview: nil,
            posterPath: nil,
            backdropPath: nil,
            releaseDate: nil,
            runtime: nil,
            voteAverage: 8.8,
            voteCount: 100,
            status: nil,
            budget: nil,
            revenue: nil,
            genres: nil,
            originalLanguage: nil,
            homepage: nil
        )
        
        vc.showMovieDetail(detail)
        
        // Before scrolling past poster, navigationItem.title should be nil
        XCTAssertNil(vc.navigationItem.title)
    }
    
    @MainActor
    func testMovieDetailInformationTableViewAndShowAllReviewsCTA() {
        let vc = MovieDetailViewController()
        _ = vc.view
        
        let detail = MovieDetailEntity(
            id: 1,
            title: "Dune",
            originalTitle: nil,
            tagline: nil,
            overview: "Overview text",
            posterPath: nil,
            backdropPath: nil,
            releaseDate: "2024-03-01",
            runtime: 120,
            voteAverage: 8.5,
            voteCount: 1000,
            status: "Released",
            budget: 100000000,
            revenue: 300000000,
            genres: [GenreEntity(id: 1, name: "Sci-Fi")],
            originalLanguage: "en",
            homepage: nil
        )
        
        vc.showMovieDetail(detail)
        
        // Verify Centered Layout Properties
        XCTAssertEqual(vc.titleLabel.textAlignment, .center)
        XCTAssertEqual(vc.taglineLabel.textAlignment, .center)
        XCTAssertEqual(vc.metaStackView.alignment, .center)
        
        // Verify Information table view
        XCTAssertEqual(vc.informationTableView.separatorStyle, .none)
        XCTAssertFalse(vc.informationTableView.isScrollEnabled)
        XCTAssertEqual(vc.informationTableView.numberOfRows(inSection: 0), 5) // Status, Release Date, Language, Budget, Revenue
        
        // Verify Reviews: when reviews count <= 3
        let fewReviews = [
            ReviewEntity(id: "1", author: "User 1", content: "Great", createdAt: nil, updatedAt: nil, url: nil, authorDetails: nil),
            ReviewEntity(id: "2", author: "User 2", content: "Awesome", createdAt: nil, updatedAt: nil, url: nil, authorDetails: nil)
        ]
        vc.showReviews(fewReviews, totalResults: 2)
        XCTAssertTrue(vc.viewAllReviewsButton.isHidden)
        XCTAssertEqual(vc.reviewsContainerStackView.arrangedSubviews.count, 2)
        
        // Verify Reviews: when reviews count > 3
        let manyReviews = [
            ReviewEntity(id: "1", author: "A", content: (1...10).map { "L\($0)" }.joined(separator: "\n"), createdAt: nil, updatedAt: nil, url: nil, authorDetails: nil),
            ReviewEntity(id: "2", author: "B", content: "C2", createdAt: nil, updatedAt: nil, url: nil, authorDetails: nil),
            ReviewEntity(id: "3", author: "C", content: "C3", createdAt: nil, updatedAt: nil, url: nil, authorDetails: nil),
            ReviewEntity(id: "4", author: "D", content: "C4", createdAt: nil, updatedAt: nil, url: nil, authorDetails: nil),
            ReviewEntity(id: "5", author: "E", content: "C5", createdAt: nil, updatedAt: nil, url: nil, authorDetails: nil)
        ]
        vc.showReviews(manyReviews, totalResults: 15)
        XCTAssertFalse(vc.viewAllReviewsButton.isHidden)
        // Only first 3 reviews should be shown in detail page
        XCTAssertEqual(vc.reviewsContainerStackView.arrangedSubviews.count, 3)
        
        // Test expand/collapse on review in MovieDetailViewController
        guard let firstReviewCell = vc.reviewsContainerStackView.arrangedSubviews.first as? ReviewCardCell else {
            XCTFail("First review cell should be ReviewCardCell")
            return
        }
        XCTAssertEqual(firstReviewCell.showMoreButton.title(for: .normal), "Show More")
        XCTAssertEqual(firstReviewCell.contentTextView.textContainer.maximumNumberOfLines, 3)
        
        // Tap Show More
        firstReviewCell.showMoreButton.sendActions(for: .touchUpInside)
        XCTAssertEqual(firstReviewCell.showMoreButton.title(for: .normal), "Show Less")
        XCTAssertEqual(firstReviewCell.contentTextView.textContainer.maximumNumberOfLines, 0)
        
        // Tap Show Less
        firstReviewCell.showMoreButton.sendActions(for: .touchUpInside)
        XCTAssertEqual(firstReviewCell.showMoreButton.title(for: .normal), "Show More")
        XCTAssertEqual(firstReviewCell.contentTextView.textContainer.maximumNumberOfLines, 3)
    }
    
    @MainActor
    func testMovieDetailVideosHorizontalCarouselAndEmptyState() {
        let vc = MovieDetailViewController()
        _ = vc.view
        
        let videos = [
            VideoEntity(id: "v1", key: "clip123", name: "Behind The Scenes", site: "YouTube", type: "Clip", official: false),
            VideoEntity(id: "v2", key: "trailer456", name: "Official Trailer", site: "YouTube", type: "Trailer", official: true)
        ]
        
        // When videos are present
        vc.showVideos(videos)
        XCTAssertEqual(vc.videosHeaderLabel.text, "Trailers & Videos (2)")
        XCTAssertFalse(vc.videosScrollView.isHidden)
        XCTAssertTrue(vc.videosEmptyLabel.isHidden)
        XCTAssertEqual(vc.videosStackView.arrangedSubviews.count, 2)
        
        guard let firstCard = vc.videosStackView.arrangedSubviews.first as? VideoCardView else {
            XCTFail("Subviews in videosStackView should be VideoCardView")
            return
        }
        XCTAssertEqual(firstCard.titleLabel.text, "Behind The Scenes")
        XCTAssertEqual(firstCard.video.key, "clip123")
        
        // When videos are empty
        vc.showVideos([])
        XCTAssertEqual(vc.videosHeaderLabel.text, "Trailers & Videos")
        XCTAssertTrue(vc.videosScrollView.isHidden)
        XCTAssertFalse(vc.videosEmptyLabel.isHidden)
        XCTAssertEqual(vc.videosStackView.arrangedSubviews.count, 0)
    }
}
