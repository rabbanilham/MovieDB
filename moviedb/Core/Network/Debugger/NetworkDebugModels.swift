#if DEBUG
import Foundation

// MARK: - Enums & Models

enum NetworkDebuggerDirection: String, Codable, Sendable {
    case inbound = "IN"
    case outbound = "OUT"
}

struct HTTPDebugRecord: Identifiable, Codable, Sendable {
    let id: UUID
    let url: URL
    let method: String
    let requestHeaders: [String: String]
    let requestBody: Data?
    let requestTimestamp: Date

    var responseStatusCode: Int?
    var responseHeaders: [String: String]?
    var responseBody: Data?
    var duration: TimeInterval?
    var errorDescription: String?

    var isSuccess: Bool {
        guard let code = responseStatusCode else { return false }
        return (200 ..< 300).contains(code)
    }

    var formattedDuration: String {
        guard let duration else { return "..." }
        if duration < 1.0 {
            return String(format: "%.0f ms", duration * 1000)
        } else {
            return String(format: "%.2f s", duration)
        }
    }

    var formattedSize: String {
        let count = responseBody?.count ?? 0
        return ByteCountFormatter.string(fromByteCount: Int64(count), countStyle: .file)
    }

    var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss.SSS"
        return formatter.string(from: requestTimestamp)
    }

    func toCurlCommand() -> String {
        var components = ["curl -X \(method)"]
        for (key, value) in requestHeaders {
            components.append("-H \"\(key): \(value)\"")
        }
        if let body = requestBody, let str = String(data: body, encoding: .utf8), !str.isEmpty {
            let escaped = str.replacingOccurrences(of: "\"", with: "\\\"")
            components.append("-d \"\(escaped)\"")
        }
        components.append("\"\(url.absoluteString)\"")
        return components.joined(separator: " \\\n  ")
    }
}

struct WebSocketMessageDebugRecord: Identifiable, Codable, Sendable {
    let id: UUID
    let timestamp: Date
    let direction: NetworkDebuggerDirection
    let eventName: String
    let payload: String
    let payloadSize: Int

    var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss.SSS"
        return formatter.string(from: timestamp)
    }
}

struct WebSocketSessionDebugRecord: Identifiable, Codable, Sendable {
    let id: UUID
    let namespace: String
    let url: String
    var status: String
    let startedAt: Date
    var messages: [WebSocketMessageDebugRecord] = []

    var messageCount: Int { messages.count }
    var inCount: Int { messages.filter { $0.direction == .inbound }.count }
    var outCount: Int { messages.filter { $0.direction == .outbound }.count }

    var formattedStartTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter.string(from: startedAt)
    }
}
#endif
