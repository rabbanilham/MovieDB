//
//  EntityTests.swift
//  moviedbTests
//
//  Created by Bagas on 27/11/26.
//

import XCTest
@testable import moviedb

final class EntityTests: XCTestCase {
    
    func testGenreDecodingAndHelpers() throws {
        let json = """
        {
            "id": 28,
            "name": "Action"
        }
        """.data(using: .utf8)!
        
        let genre = try JSONDecoder().decode(GenreEntity.self, from: json)
        XCTAssertEqual(genre.id, 28)
        XCTAssertEqual(genre.name, "Action")
        XCTAssertEqual(genre.systemIconName, "flame.fill")
    }
    
    func testMovieEntityDecodingAndHelpers() throws {
        let json = """
        {
            "id": 100,
            "title": "Interstellar",
            "overview": "A space epic.",
            "poster_path": "/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg",
            "backdrop_path": "/xJHokMbljvjADYdit5fK5VQsXEG.jpg",
            "release_date": "2014-11-05",
            "vote_average": 8.6,
            "vote_count": 34000
        }
        """.data(using: .utf8)!
        
        let movie = try JSONDecoder().decode(MovieEntity.self, from: json)
        XCTAssertEqual(movie.id, 100)
        XCTAssertEqual(movie.title, "Interstellar")
        XCTAssertEqual(movie.releaseYear, "2014")
        XCTAssertEqual(movie.formattedRating, "8.6")
        XCTAssertNotNil(movie.posterURL)
        XCTAssertNotNil(movie.backdropURL)
    }
    
    func testMovieDetailEntityHelpers() throws {
        let json = """
        {
            "id": 550,
            "title": "Fight Club",
            "tagline": "Mischief. Mayhem. Soap.",
            "overview": "An insomniac office worker...",
            "release_date": "1999-10-15",
            "runtime": 139,
            "vote_average": 8.433,
            "status": "Released",
            "budget": 63000000,
            "revenue": 100853753,
            "genres": [
                { "id": 18, "name": "Drama" },
                { "id": 53, "name": "Thriller" }
            ],
            "original_language": "en"
        }
        """.data(using: .utf8)!
        
        let detail = try JSONDecoder().decode(MovieDetailEntity.self, from: json)
        XCTAssertEqual(detail.id, 550)
        XCTAssertEqual(detail.formattedRuntime, "2h 19m")
        XCTAssertEqual(detail.formattedRating, "8.4")
        XCTAssertEqual(detail.genreNames, "Drama, Thriller")
        XCTAssertTrue(detail.formattedBudget.contains("63,000,000"))
        XCTAssertTrue(detail.formattedRevenue.contains("100,853,753"))
    }
    
    func testVideoEntityHelpers() throws {
        let json = """
        {
            "id": "vid123",
            "key": "dQw4w9WgXcQ",
            "name": "Official Main Trailer",
            "site": "YouTube",
            "type": "Trailer",
            "official": true
        }
        """.data(using: .utf8)!
        
        let video = try JSONDecoder().decode(VideoEntity.self, from: json)
        XCTAssertTrue(video.isYouTube)
        XCTAssertTrue(video.isTrailer)
        XCTAssertEqual(video.youtubeWatchURL?.absoluteString, "https://www.youtube.com/watch?v=dQw4w9WgXcQ")
        XCTAssertNotNil(video.youtubeEmbedURL)
        XCTAssertNotNil(video.youtubeThumbnailURL)
    }
    
    func testReviewEntityHelpers() throws {
        let json = """
        {
            "id": "rev1",
            "author": "MovieLover",
            "content": "Masterpiece!",
            "created_at": "2023-08-12T10:15:30.000Z",
            "author_details": {
                "name": "Alex Smith",
                "username": "alex",
                "avatar_path": "/avatar.jpg",
                "rating": 9.0
            }
        }
        """.data(using: .utf8)!
        
        let review = try JSONDecoder().decode(ReviewEntity.self, from: json)
        XCTAssertEqual(review.authorDetails?.displayName, "Alex Smith")
        XCTAssertEqual(review.authorDetails?.rating, 9.0)
        XCTAssertFalse(review.formattedDate.isEmpty)
    }
}
