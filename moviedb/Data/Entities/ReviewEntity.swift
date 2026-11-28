//
//  ReviewEntity.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

struct ReviewEntity: Decodable, Equatable, Identifiable {
    let id: String
    let author: String
    let content: String
    let createdAt: String?
    let updatedAt: String?
    let url: String?
    let authorDetails: AuthorDetailsEntity?
    
    enum CodingKeys: String, CodingKey {
        case id
        case author
        case content
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case url
        case authorDetails = "author_details"
    }
    
    var formattedDate: String {
        guard let createdAt = createdAt else { return "" }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        var date = formatter.date(from: createdAt)
        if date == nil {
            let standardISO = ISO8601DateFormatter()
            date = standardISO.date(from: createdAt)
        }
        guard let validDate = date else {
            return String(createdAt.prefix(10))
        }
        let output = DateFormatter()
        output.dateStyle = .medium
        return output.string(from: validDate)
    }
}

struct AuthorDetailsEntity: Decodable, Equatable {
    let name: String?
    let username: String?
    let avatarPath: String?
    let rating: Double?
    
    enum CodingKeys: String, CodingKey {
        case name
        case username
        case avatarPath = "avatar_path"
        case rating
    }
    
    var avatarURL: URL? {
        AppConfig.buildImageURL(path: avatarPath, quality: .small)
    }
    
    var displayName: String {
        if let name = name, !name.trimmingCharacters(in: .whitespaces).isEmpty {
            return name
        }
        return username ?? "Reviewer"
    }
}
