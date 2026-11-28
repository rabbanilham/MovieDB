#if DEBUG
import Foundation

// MARK: - Central Store (Persisted to Disk Across App Launches)

@MainActor
final class NetworkDebuggerStore {
    static let shared = NetworkDebuggerStore()

    private(set) var httpRecords: [HTTPDebugRecord] = []
    private(set) var wsSessions: [UUID: WebSocketSessionDebugRecord] = [:]
    private(set) var activeWsSessionId: UUID?

    var onUpdate: (() -> Void)?

    private let maxRecords = 100
    private let storageURL: URL
    private let ioQueue = DispatchQueue(label: "com.rabbanilham.moviedb.networkdebugger.io", qos: .utility)

    private struct PersistedDebugData: Codable {
        let httpRecords: [HTTPDebugRecord]
        let wsSessions: [WebSocketSessionDebugRecord]
    }

    init(storageURL: URL? = nil) {
        if let customURL = storageURL {
            self.storageURL = customURL
        } else {
            let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            self.storageURL = folder.appendingPathComponent("moviedb_network_debugger_records.json")
        }
        loadFromDisk()
    }

    func loadFromDisk() {
        let fileURL = self.storageURL
        var loadedData: PersistedDebugData?
        ioQueue.sync {
            guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
            do {
                let data = try Data(contentsOf: fileURL)
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .millisecondsSince1970
                loadedData = try decoder.decode(PersistedDebugData.self, from: data)
            } catch {}
        }
        if let decoded = loadedData {
            self.httpRecords = decoded.httpRecords
            var dict: [UUID: WebSocketSessionDebugRecord] = [:]
            for session in decoded.wsSessions {
                dict[session.id] = session
            }
            self.wsSessions = dict
            self.activeWsSessionId = decoded.wsSessions.first?.id
        }
    }

    private func scheduleSave() {
        let dataToSave = PersistedDebugData(
            httpRecords: self.httpRecords,
            wsSessions: Array(self.wsSessions.values)
        )
        let fileURL = self.storageURL
        ioQueue.async {
            do {
                let encoder = JSONEncoder()
                encoder.dateEncodingStrategy = .millisecondsSince1970
                let data = try encoder.encode(dataToSave)
                try data.write(to: fileURL, options: [.atomic])
            } catch {}
        }
    }

    func saveSynchronously() {
        let dataToSave = PersistedDebugData(
            httpRecords: self.httpRecords,
            wsSessions: Array(self.wsSessions.values)
        )
        let fileURL = self.storageURL
        ioQueue.sync {
            do {
                let encoder = JSONEncoder()
                encoder.dateEncodingStrategy = .millisecondsSince1970
                let data = try encoder.encode(dataToSave)
                try data.write(to: fileURL, options: [.atomic])
            } catch {}
        }
    }

    func logHTTPRequest(url: URL, method: String, headers: [String: String], body: Data?) -> UUID {
        let id = UUID()
        let record = HTTPDebugRecord(
            id: id,
            url: url,
            method: method,
            requestHeaders: headers,
            requestBody: body,
            requestTimestamp: Date()
        )
        httpRecords.insert(record, at: 0)
        if httpRecords.count > maxRecords {
            httpRecords.removeLast()
        }
        scheduleSave()
        onUpdate?()
        return id
    }

    func logHTTPResponse(
        id: UUID,
        statusCode: Int?,
        headers: [String: String]?,
        body: Data?,
        duration: TimeInterval,
        error: String?
    ) {
        guard let index = httpRecords.firstIndex(where: { $0.id == id }) else { return }
        httpRecords[index].responseStatusCode = statusCode
        httpRecords[index].responseHeaders = headers
        httpRecords[index].responseBody = body
        httpRecords[index].duration = duration
        httpRecords[index].errorDescription = error
        scheduleSave()
        onUpdate?()
    }

    func clearAll() {
        httpRecords.removeAll()
        wsSessions.removeAll()
        activeWsSessionId = nil
        let fileURL = storageURL
        ioQueue.sync {
            try? FileManager.default.removeItem(at: fileURL)
        }
        onUpdate?()
    }
}
#endif
