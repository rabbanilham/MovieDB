//
//  NetworkManager.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import Foundation

final class NetworkManager: NetworkProtocol {
    private let session: URLSession
    private let decoder: JSONDecoder
    
    init(session: URLSession = .shared) {
        self.session = session
        let decoder = JSONDecoder()
        self.decoder = decoder
    }
    
    func fetch<T: Decodable>(endpoint: Endpoint) async throws -> T {
        guard let url = endpoint.url else {
            throw ServiceErrors.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 20
        
        #if DEBUG
        let startTime = Date()
        let debugId = await MainActor.run {
            NetworkDebuggerStore.shared.logHTTPRequest(
                url: url,
                method: request.httpMethod ?? "GET",
                headers: request.allHTTPHeaderFields ?? [:],
                body: request.httpBody
            )
        }
        #endif
        
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            #if DEBUG
            let duration = Date().timeIntervalSince(startTime)
            await MainActor.run {
                NetworkDebuggerStore.shared.logHTTPResponse(
                    id: debugId,
                    statusCode: nil,
                    headers: nil,
                    body: nil,
                    duration: duration,
                    error: error.localizedDescription
                )
            }
            #endif
            throw ServiceErrors.networkError(error.localizedDescription)
        }
        
        guard let httpResponse = response as? HTTPURLResponse else {
            #if DEBUG
            let duration = Date().timeIntervalSince(startTime)
            await MainActor.run {
                NetworkDebuggerStore.shared.logHTTPResponse(
                    id: debugId,
                    statusCode: nil,
                    headers: nil,
                    body: data,
                    duration: duration,
                    error: "Invalid server response"
                )
            }
            #endif
            throw ServiceErrors.networkError("Invalid server response")
        }
        
        #if DEBUG
        let duration = Date().timeIntervalSince(startTime)
        let responseHeaders = httpResponse.allHeaderFields as? [String: String] ?? [:]
        #endif
        
        switch httpResponse.statusCode {
        case 200...299:
            #if DEBUG
            await MainActor.run {
                NetworkDebuggerStore.shared.logHTTPResponse(
                    id: debugId,
                    statusCode: httpResponse.statusCode,
                    headers: responseHeaders,
                    body: data,
                    duration: duration,
                    error: nil
                )
            }
            #endif
        case 400...499:
            let serverMsg = try? JSONDecoder().decode(TMDBErrorResponse.self, from: data).statusMessage
            #if DEBUG
            await MainActor.run {
                NetworkDebuggerStore.shared.logHTTPResponse(
                    id: debugId,
                    statusCode: httpResponse.statusCode,
                    headers: responseHeaders,
                    body: data,
                    duration: duration,
                    error: serverMsg ?? "Client error (\(httpResponse.statusCode))"
                )
            }
            #endif
            throw ServiceErrors.internalError(statusCode: httpResponse.statusCode, message: serverMsg)
        default:
            let serverMsg = try? JSONDecoder().decode(TMDBErrorResponse.self, from: data).statusMessage
            #if DEBUG
            await MainActor.run {
                NetworkDebuggerStore.shared.logHTTPResponse(
                    id: debugId,
                    statusCode: httpResponse.statusCode,
                    headers: responseHeaders,
                    body: data,
                    duration: duration,
                    error: serverMsg ?? "Server error (\(httpResponse.statusCode))"
                )
            }
            #endif
            throw ServiceErrors.serverError(statusCode: httpResponse.statusCode, message: serverMsg)
        }
        
        do {
            let result = try decoder.decode(T.self, from: data)
            return result
        } catch {
            throw ServiceErrors.decodingError(error.localizedDescription)
        }
    }
}

struct TMDBErrorResponse: Decodable {
    let statusCode: Int?
    let statusMessage: String?
    let success: Bool?
    
    enum CodingKeys: String, CodingKey {
        case statusCode = "status_code"
        case statusMessage = "status_message"
        case success
    }
}
