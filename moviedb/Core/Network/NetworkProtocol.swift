//
//  NetworkProtocol.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

protocol NetworkProtocol {
    func fetch<T: Decodable>(endpoint: Endpoint) async throws -> T
}
