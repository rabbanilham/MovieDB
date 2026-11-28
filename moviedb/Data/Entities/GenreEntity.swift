//
//  GenreEntity.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

struct GenreResponse: Decodable {
    let genres: [GenreEntity]
}

struct GenreEntity: Decodable, Equatable, Identifiable {
    let id: Int
    let name: String
    
    // UI presentation helper icon
    var systemIconName: String {
        switch name.lowercased() {
        case "action": return "flame.fill"
        case "adventure": return "map.fill"
        case "animation": return "sparkles"
        case "comedy": return "face.smiling.fill"
        case "crime": return "shield.lefthalf.filled"
        case "documentary": return "video.fill"
        case "drama": return "theatermasks.fill"
        case "family": return "heart.fill"
        case "fantasy": return "wand.and.stars"
        case "history": return "book.closed.fill"
        case "horror": return "bolt.fill"
        case "music": return "music.note"
        case "mystery": return "magnifyingglass"
        case "romance": return "heart.circle.fill"
        case "science fiction", "sci-fi": return "atom"
        case "tv movie": return "tv.fill"
        case "thriller": return "exclamationmark.triangle.fill"
        case "war": return "flag.fill"
        case "western": return "sun.max.fill"
        default: return "film"
        }
    }
}
