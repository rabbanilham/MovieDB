//
//  AppConfig.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

enum AppConfig {
    static var apiKey: String {
        if let key = ProcessInfo.processInfo.environment["TMDB_API_KEY"], !key.isEmpty {
            return key
        }
        if let key = Bundle.main.object(forInfoDictionaryKey: "TMDBApiKey") as? String, !key.isEmpty {
            return key
        }
        // Default working TMDB API key
        return "328c283cd27bd1877d9080ccb1604c91"
    }
    
    static let apiBaseURL = "https://api.themoviedb.org/3"
    static let imageBaseURL = "https://image.tmdb.org/t/p"
    
    enum ImageQuality: String {
        case small = "w185"
        case medium = "w500"
        case large = "w780"
        case original = "original"
    }
    
    static func buildImageURL(path: String?, quality: ImageQuality = .medium) -> URL? {
        guard let path = path, !path.isEmpty else { return nil }
        if path.hasPrefix("http://") || path.hasPrefix("https://") {
            return URL(string: path)
        }
        // Handle gravatar paths like "/https://secure.gravatar.com..."
        if path.hasPrefix("/https:") || path.hasPrefix("/http:") {
            let sanitized = String(path.dropFirst())
            return URL(string: sanitized)
        }
        let formattedPath = path.hasPrefix("/") ? path : "/\(path)"
        return URL(string: "\(imageBaseURL)/\(quality.rawValue)\(formattedPath)")
    }
}
