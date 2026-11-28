//
//  MockNetworkManager.swift
//  moviedbTests
//
//  Created by Bagas on 27/11/26.
//

import Foundation
@testable import moviedb

final class MockNetworkManager: NetworkProtocol {
    var resultToReturn: Any?
    var errorToThrow: Error?
    private(set) var requestedEndpoints: [Endpoint] = []
    
    func fetch<T: Decodable>(endpoint: Endpoint) async throws -> T {
        requestedEndpoints.append(endpoint)
        
        if let error = errorToThrow {
            throw error
        }
        
        if let result = resultToReturn as? T {
            return result
        }
        
        throw ServiceErrors.emptyData
    }
}
