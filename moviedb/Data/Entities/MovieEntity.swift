//
//  MovieEntity.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

struct MovieEntity: Decodable, Equatable, Identifiable {
    let id: Int
    let title: String
    let originalTitle: String?
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let voteAverage: Double?
    let voteCount: Int?
    let genreIds: [Int]?
    let popularity: Double?
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case originalTitle = "original_title"
        case overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case genreIds = "genre_ids"
        case popularity
    }
    
    var posterURL: URL? {
        AppConfig.buildImageURL(path: posterPath, quality: .medium)
    }
    
    var backdropURL: URL? {
        AppConfig.buildImageURL(path: backdropPath, quality: .large)
    }
    
    var formattedRating: String {
        guard let rating = voteAverage, rating > 0 else { return "N/A" }
        return String(format: "%.1f", rating)
    }
    
    var releaseYear: String {
        guard let releaseDate = releaseDate, releaseDate.count >= 4 else { return "Unknown" }
        return String(releaseDate.prefix(4))
    }
}
