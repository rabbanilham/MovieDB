//
//  VideoEntity.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

struct VideoResponse: Decodable {
    let id: Int?
    let results: [VideoEntity]
}

struct VideoEntity: Decodable, Equatable, Identifiable {
    let id: String
    let key: String
    let name: String
    let site: String
    let type: String
    let official: Bool?
    
    var isYouTube: Bool {
        site.lowercased() == "youtube"
    }
    
    var isTrailer: Bool {
        isYouTube && type.lowercased() == "trailer"
    }
    
    var isTeaser: Bool {
        isYouTube && type.lowercased() == "teaser"
    }
    
    var youtubeWatchURL: URL? {
        guard isYouTube else { return nil }
        return URL(string: "https://www.youtube.com/watch?v=\(key)")
    }
    
    var youtubeEmbedURL: URL? {
        guard isYouTube else { return nil }
        return URL(string: "https://www.youtube.com/embed/\(key)?autoplay=1&playsinline=1&enablejsapi=1&rel=0")
    }
    
    var youtubeThumbnailURL: URL? {
        guard isYouTube else { return nil }
        return URL(string: "https://img.youtube.com/vi/\(key)/hqdefault.jpg")
    }
}
