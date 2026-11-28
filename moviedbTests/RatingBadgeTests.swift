//
//  RatingBadgeTests.swift
//  moviedbTests
//
//  Created by Bagas on 28/11/26.
//

import XCTest
@testable import moviedb

final class RatingBadgeTests: XCTestCase {
    
    @MainActor
    func testRatingBadgeViewDoubleConfiguration() {
        let badge = RatingBadgeView()
        
        // Positive rating
        badge.configure(with: 8.5)
        XCTAssertFalse(badge.isHidden)
        XCTAssertEqual(badge.ratingLabel.text, "8.5")
        
        // Zero rating should hide badge
        badge.configure(with: 0.0)
        XCTAssertTrue(badge.isHidden)
        
        // Nil rating should hide badge
        badge.configure(with: nil as Double?)
        XCTAssertTrue(badge.isHidden)
    }
    
    @MainActor
    func testRatingBadgeViewStringConfiguration() {
        let badge = RatingBadgeView()
        
        // Valid formatted string
        badge.configure(with: "7.7")
        XCTAssertFalse(badge.isHidden)
        XCTAssertEqual(badge.ratingLabel.text, "7.7")
        
        // N/A rating string
        badge.configure(with: "N/A")
        XCTAssertFalse(badge.isHidden)
        XCTAssertEqual(badge.ratingLabel.text, "N/A")
        
        // Empty string should hide
        badge.configure(with: "")
        XCTAssertTrue(badge.isHidden)
        
        // Nil string should hide
        badge.configure(with: nil as String?)
        XCTAssertTrue(badge.isHidden)
    }
    
    @MainActor
    func testMovieCardCellUsesRatingBadgeView() {
        let cell = MovieCardCell(style: .default, reuseIdentifier: MovieCardCell.reuseIdentifier)
        
        let movie = MovieEntity(
            id: 101,
            title: "Interstellar",
            originalTitle: "Interstellar",
            overview: "A team of explorers travel through a wormhole in space...",
            posterPath: "/poster.jpg",
            backdropPath: "/backdrop.jpg",
            releaseDate: "2014-11-07",
            voteAverage: 8.7,
            voteCount: 30000,
            genreIds: [878],
            popularity: 150.0
        )
        
        cell.configure(with: movie)
        
        XCTAssertFalse(cell.ratingBadge.isHidden)
        XCTAssertEqual(cell.ratingBadge.ratingLabel.text, "8.7")
    }
}
