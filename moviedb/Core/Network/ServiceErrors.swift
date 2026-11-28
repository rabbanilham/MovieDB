//
//  ServiceErrors.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

enum ServiceErrors: LocalizedError, Equatable {
    case invalidURL
    case networkError(String)
    case internalError(statusCode: Int, message: String?)
    case serverError(statusCode: Int, message: String?)
    case decodingError(String)
    case emptyData
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The requested URL is invalid."
        case .networkError(let description):
            return "Network connection issue: \(description)"
        case .internalError(let code, let message):
            return message ?? "Client request failed with status code \(code)."
        case .serverError(let code, let message):
            return message ?? "Server error occurred with status code \(code). Please try again later."
        case .decodingError(let description):
            return "Failed to parse data: \(description)"
        case .emptyData:
            return "No data returned from the server."
        }
    }
    
    static func == (lhs: ServiceErrors, rhs: ServiceErrors) -> Bool {
        switch (lhs, rhs) {
        case (.invalidURL, .invalidURL):
            return true
        case (.emptyData, .emptyData):
            return true
        case let (.networkError(l), .networkError(r)):
            return l == r
        case let (.decodingError(l), .decodingError(r)):
            return l == r
        case let (.internalError(lc, lm), .internalError(rc, rm)):
            return lc == rc && lm == rm
        case let (.serverError(lc, lm), .serverError(rc, rm)):
            return lc == rc && lm == rm
        default:
            return false
        }
    }
}
