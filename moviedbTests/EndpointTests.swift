//
//  EndpointTests.swift
//  moviedbTests
//
//  Created by Bagas on 27/11/26.
//

import XCTest
@testable import moviedb

final class EndpointTests: XCTestCase {
    
    func testMovieGenresEndpoint() {
        let endpoint = Endpoint.movieGenres
        XCTAssertEqual(endpoint.path, "/genre/movie/list")
        guard let url = endpoint.url else {
            XCTFail("Endpoint URL should not be nil")
            return
        }
        XCTAssertTrue(url.absoluteString.contains("/genre/movie/list"))
        XCTAssertTrue(url.absoluteString.contains("api_key="))
        XCTAssertTrue(url.absoluteString.contains("language=en-US"))
    }
    
    func testDiscoverMoviesEndpoint() {
        let endpoint = Endpoint.discoverMovies(genreId: 28, page: 2, sortBy: "popularity.desc")
        XCTAssertEqual(endpoint.path, "/discover/movie")
        guard let url = endpoint.url else {
            XCTFail("Endpoint URL should not be nil")
            return
        }
        XCTAssertTrue(url.absoluteString.contains("with_genres=28"))
        XCTAssertTrue(url.absoluteString.contains("page=2"))
        XCTAssertTrue(url.absoluteString.contains("sort_by=popularity.desc"))
    }
    
    func testSearchMoviesEndpoint() {
        let endpoint = Endpoint.searchMovies(query: "Inception", page: 1)
        XCTAssertEqual(endpoint.path, "/search/movie")
        guard let url = endpoint.url else {
            XCTFail("Endpoint URL should not be nil")
            return
        }
        XCTAssertTrue(url.absoluteString.contains("query=Inception"))
        XCTAssertTrue(url.absoluteString.contains("page=1"))
    }
    
    func testMovieDetailEndpoint() {
        let endpoint = Endpoint.movieDetail(id: 550)
        XCTAssertEqual(endpoint.path, "/movie/550")
        guard let url = endpoint.url else {
            XCTFail("Endpoint URL should not be nil")
            return
        }
        XCTAssertTrue(url.absoluteString.contains("/movie/550"))
    }
    
    func testMovieVideosEndpoint() {
        let endpoint = Endpoint.movieVideos(id: 550)
        XCTAssertEqual(endpoint.path, "/movie/550/videos")
        guard let url = endpoint.url else {
            XCTFail("Endpoint URL should not be nil")
            return
        }
        XCTAssertTrue(url.absoluteString.contains("/movie/550/videos"))
    }
    
    func testMovieReviewsEndpoint() {
        let endpoint = Endpoint.movieReviews(id: 550, page: 3)
        XCTAssertEqual(endpoint.path, "/movie/550/reviews")
        guard let url = endpoint.url else {
            XCTFail("Endpoint URL should not be nil")
            return
        }
        XCTAssertTrue(url.absoluteString.contains("/movie/550/reviews"))
        XCTAssertTrue(url.absoluteString.contains("page=3"))
    }
}
