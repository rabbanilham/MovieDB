//
//  Endpoint.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

enum Endpoint: Equatable {
    case movieGenres
    case discoverMovies(genreId: Int, page: Int, sortBy: String = "popularity.desc")
    case searchMovies(query: String, page: Int)
    case movieDetail(id: Int)
    case movieVideos(id: Int)
    case movieReviews(id: Int, page: Int)
    
    var path: String {
        switch self {
        case .movieGenres:
            return "/genre/movie/list"
        case .discoverMovies:
            return "/discover/movie"
        case .searchMovies:
            return "/search/movie"
        case .movieDetail(let id):
            return "/movie/\(id)"
        case .movieVideos(let id):
            return "/movie/\(id)/videos"
        case .movieReviews(let id, _):
            return "/movie/\(id)/reviews"
        }
    }
    
    var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = [
            URLQueryItem(name: "api_key", value: AppConfig.apiKey),
            URLQueryItem(name: "language", value: "en-US")
        ]
        
        switch self {
        case .movieGenres:
            break
            
        case .discoverMovies(let genreId, let page, let sortBy):
            items.append(URLQueryItem(name: "with_genres", value: "\(genreId)"))
            items.append(URLQueryItem(name: "page", value: "\(page)"))
            items.append(URLQueryItem(name: "sort_by", value: sortBy))
            items.append(URLQueryItem(name: "include_adult", value: "false"))
            
        case .searchMovies(let query, let page):
            items.append(URLQueryItem(name: "query", value: query))
            items.append(URLQueryItem(name: "page", value: "\(page)"))
            items.append(URLQueryItem(name: "include_adult", value: "false"))
            
        case .movieDetail:
            break
            
        case .movieVideos:
            break
            
        case .movieReviews(_, let page):
            items.append(URLQueryItem(name: "page", value: "\(page)"))
        }
        
        return items
    }
    
    var url: URL? {
        var components = URLComponents(string: AppConfig.apiBaseURL + path)
        components?.queryItems = queryItems
        return components?.url
    }
}
