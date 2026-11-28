//
//  MovieDetailEntity.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

struct MovieDetailEntity: Decodable, Equatable, Identifiable {
    let id: Int
    let title: String
    let originalTitle: String?
    let tagline: String?
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let runtime: Int?
    let voteAverage: Double?
    let voteCount: Int?
    let status: String?
    let budget: Int?
    let revenue: Int?
    let genres: [GenreEntity]?
    let originalLanguage: String?
    let homepage: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case originalTitle = "original_title"
        case tagline
        case overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case releaseDate = "release_date"
        case runtime
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case status
        case budget
        case revenue
        case genres
        case originalLanguage = "original_language"
        case homepage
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
    
    var formattedRuntime: String {
        guard let runtime = runtime, runtime > 0 else { return "N/A" }
        let hours = runtime / 60
        let minutes = runtime % 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }
    
    var formattedReleaseDate: String {
        guard let releaseDate = releaseDate, !releaseDate.isEmpty else { return "N/A" }
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        if let date = inputFormatter.date(from: releaseDate) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateStyle = .medium
            return outputFormatter.string(from: date)
        }
        return releaseDate
    }
    
    var releaseYear: String {
        guard let releaseDate = releaseDate, releaseDate.count >= 4 else { return "N/A" }
        return String(releaseDate.prefix(4))
    }
    
    var genreNames: String {
        guard let genres = genres, !genres.isEmpty else { return "" }
        return genres.map { $0.name }.joined(separator: ", ")
    }
    
    var formattedBudget: String {
        guard let budget = budget, budget > 0 else { return "N/A" }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "$"
        formatter.locale = Locale(identifier: "en_US")
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: budget)) ?? "$\(budget)"
    }
    
    var formattedRevenue: String {
        guard let revenue = revenue, revenue > 0 else { return "N/A" }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "$"
        formatter.locale = Locale(identifier: "en_US")
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: revenue)) ?? "$\(revenue)"
    }
}
