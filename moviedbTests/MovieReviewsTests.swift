//
//  MovieReviewsTests.swift
//  moviedbTests
//
//  Created by Bagas on 27/11/26.
//

import XCTest
@testable import moviedb

final class MovieReviewsTests: XCTestCase {
    
    private final class MockView: MovieReviewsViewProtocol {
        var presenter: MovieReviewsPresenterProtocol?
        var didCallShowLoading = false
        var didCallHideLoading = false
        var receivedReviews: [ReviewEntity]?
        var appendedReviews: [ReviewEntity]?
        var didCallShowEmpty = false
        var receivedError: String?
        var paginationLoading = false
        var receivedPaginationError: String?
        
        func showLoading() { didCallShowLoading = true }
        func hideLoading() { didCallHideLoading = true }
        func showReviews(_ reviews: [ReviewEntity]) { receivedReviews = reviews }
        func appendReviews(_ reviews: [ReviewEntity]) { appendedReviews = reviews }
        func showEmpty() { didCallShowEmpty = true }
        func showError(message: String) { receivedError = message }
        func showPaginationLoading() { paginationLoading = true }
        func hidePaginationLoading() { paginationLoading = false }
        func showPaginationError(message: String) { receivedPaginationError = message }
    }
    
    private final class MockInteractor: MovieReviewsInteractorInputProtocol {
        weak var presenter: MovieReviewsInteractorOutputProtocol?
        var requestedPage: Int?
        
        func fetchReviews(movieId: Int, page: Int) async {
            requestedPage = page
            if page == 1 {
                let r1 = ReviewEntity(id: "r1", author: "User1", content: "Great movie", createdAt: "2024-01-01", updatedAt: nil, url: nil, authorDetails: nil)
                presenter?.didFetchReviews([r1], page: 1, totalPages: 2)
            } else if page == 2 {
                let r2 = ReviewEntity(id: "r2", author: "User2", content: "Loved it!", createdAt: "2024-01-02", updatedAt: nil, url: nil, authorDetails: nil)
                presenter?.didFetchReviews([r2], page: 2, totalPages: 2)
            }
        }
    }
    
    func testReviewsInitialLoadAndEndlessScrolling() async {
        let view = MockView()
        let interactor = MockInteractor()
        let presenter = MovieReviewsPresenter(movieId: 123, movieTitle: "Test Movie")
        
        presenter.view = view
        presenter.interactor = interactor
        interactor.presenter = presenter
        
        presenter.viewDidLoad()
        XCTAssertTrue(view.didCallShowLoading)
        
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        XCTAssertEqual(presenter.reviews.count, 1)
        XCTAssertEqual(view.receivedReviews?.first?.author, "User1")
        XCTAssertTrue(presenter.hasMorePages)
        
        // Endless scrolling: load page 2
        presenter.loadMore()
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        XCTAssertEqual(interactor.requestedPage, 2)
        XCTAssertEqual(presenter.reviews.count, 2)
        XCTAssertEqual(view.appendedReviews?.first?.author, "User2")
        XCTAssertFalse(presenter.hasMorePages)
    }
    
    @MainActor
    func testReviewCardCellTextViewAndExpandCollapse() {
        let cell = ReviewCardCell(style: .default, reuseIdentifier: ReviewCardCell.reuseIdentifier)
        
        let review = ReviewEntity(
            id: "rev1",
            author: "MovieLover",
            content: (1...10).map { "Line \($0): The quick brown fox jumps over the lazy dog." }.joined(separator: "\n"),
            createdAt: "2024-05-01T12:00:00.000Z",
            updatedAt: nil,
            url: nil,
            authorDetails: AuthorDetailsEntity(name: "John Doe", username: "johndoe", avatarPath: nil, rating: 9.0)
        )
        
        var toggleCalled = false
        cell.configure(with: review, isExpanded: false) {
            toggleCalled = true
        }
        
        // Check UITextView configuration
        XCTAssertFalse(cell.contentTextView.isEditable)
        XCTAssertFalse(cell.contentTextView.isScrollEnabled)
        XCTAssertEqual(cell.contentTextView.textContainerInset, .zero)
        XCTAssertEqual(cell.contentTextView.textContainer.lineFragmentPadding, 0)
        XCTAssertEqual(cell.contentTextView.text, review.content)
        
        // Initial state is collapsed (max 3 lines)
        XCTAssertEqual(cell.contentTextView.textContainer.maximumNumberOfLines, 3)
        XCTAssertEqual(cell.showMoreButton.title(for: .normal), "Show More")
        
        // Tap show more
        cell.showMoreButton.sendActions(for: .touchUpInside)
        XCTAssertTrue(toggleCalled)
        
        // Expand
        cell.setExpanded(true)
        XCTAssertEqual(cell.contentTextView.textContainer.maximumNumberOfLines, 0)
        XCTAssertEqual(cell.showMoreButton.title(for: .normal), "Show Less")
        
        // Collapse back
        cell.setExpanded(false)
        XCTAssertEqual(cell.contentTextView.textContainer.maximumNumberOfLines, 3)
        XCTAssertEqual(cell.showMoreButton.title(for: .normal), "Show More")
        
        cell.frame = CGRect(x: 0, y: 0, width: 375, height: 1000)
        cell.layoutIfNeeded()
        let collapsedHeight = cell.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize).height
        
        cell.setExpanded(true)
        cell.layoutIfNeeded()
        let expandedHeight = cell.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize).height
        XCTAssertGreaterThan(expandedHeight, collapsedHeight)
    }
}
