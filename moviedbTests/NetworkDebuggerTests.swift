#if DEBUG
import XCTest
@testable import moviedb

final class NetworkDebuggerTests: XCTestCase {
    
    @MainActor
    override func setUp() {
        super.setUp()
        NetworkDebuggerStore.shared.clearAll()
    }
    
    @MainActor
    func testLogHTTPRequestAndResponse() {
        let store = NetworkDebuggerStore.shared
        let url = URL(string: "https://api.themoviedb.org/3/genre/movie/list?api_key=test")!
        let headers = ["Accept": "application/json"]
        let body = "{\"query\":\"test\"}".data(using: .utf8)
        
        let id = store.logHTTPRequest(url: url, method: "GET", headers: headers, body: body)
        XCTAssertEqual(store.httpRecords.count, 1)
        
        let record = store.httpRecords.first!
        XCTAssertEqual(record.id, id)
        XCTAssertEqual(record.url, url)
        XCTAssertEqual(record.method, "GET")
        XCTAssertEqual(record.requestHeaders["Accept"], "application/json")
        XCTAssertNil(record.responseStatusCode)
        
        let responseData = "{\"genres\":[]}".data(using: .utf8)
        store.logHTTPResponse(
            id: id,
            statusCode: 200,
            headers: ["Content-Type": "application/json"],
            body: responseData,
            duration: 0.15,
            error: nil
        )
        
        let updatedRecord = store.httpRecords.first!
        XCTAssertEqual(updatedRecord.responseStatusCode, 200)
        XCTAssertTrue(updatedRecord.isSuccess)
        XCTAssertEqual(updatedRecord.duration, 0.15)
        XCTAssertEqual(updatedRecord.formattedDuration, "150 ms")
        XCTAssertNotNil(updatedRecord.formattedSize)
        XCTAssertNil(updatedRecord.errorDescription)
    }
    
    @MainActor
    func testHTTPDebugRecordCurlGeneration() {
        let url = URL(string: "https://api.themoviedb.org/3/movie/550")!
        let record = HTTPDebugRecord(
            id: UUID(),
            url: url,
            method: "GET",
            requestHeaders: ["Authorization": "Bearer token123"],
            requestBody: nil,
            requestTimestamp: Date()
        )
        
        let curl = record.toCurlCommand()
        XCTAssertTrue(curl.contains("curl -X GET"))
        XCTAssertTrue(curl.contains("-H \"Authorization: Bearer token123\""))
        XCTAssertTrue(curl.contains("\"https://api.themoviedb.org/3/movie/550\""))
    }
    
    @MainActor
    func testHTTPDebugRecordFormatting() {
        let recordMs = HTTPDebugRecord(
            id: UUID(),
            url: URL(string: "https://example.com")!,
            method: "POST",
            requestHeaders: [:],
            requestBody: nil,
            requestTimestamp: Date(),
            responseStatusCode: 201,
            responseHeaders: nil,
            responseBody: Data(repeating: 0, count: 2048),
            duration: 0.05,
            errorDescription: nil
        )
        XCTAssertTrue(recordMs.isSuccess)
        XCTAssertEqual(recordMs.formattedDuration, "50 ms")
        XCTAssertFalse(recordMs.formattedSize.isEmpty)
        
        let recordSec = HTTPDebugRecord(
            id: UUID(),
            url: URL(string: "https://example.com")!,
            method: "GET",
            requestHeaders: [:],
            requestBody: nil,
            requestTimestamp: Date(),
            responseStatusCode: 500,
            responseHeaders: nil,
            responseBody: nil,
            duration: 2.345,
            errorDescription: "Internal Server Error"
        )
        XCTAssertFalse(recordSec.isSuccess)
        XCTAssertEqual(recordSec.formattedDuration, "2.35 s")
    }
    
    @MainActor
    func testClearAllRecords() {
        let store = NetworkDebuggerStore.shared
        _ = store.logHTTPRequest(url: URL(string: "https://example.com/1")!, method: "GET", headers: [:], body: nil)
        _ = store.logHTTPRequest(url: URL(string: "https://example.com/2")!, method: "GET", headers: [:], body: nil)
        XCTAssertEqual(store.httpRecords.count, 2)
        
        store.clearAll()
        XCTAssertEqual(store.httpRecords.count, 0)
    }
    
    @MainActor
    func testFloatingNetworkDebugChipUI() {
        let chip = FloatingNetworkDebugChip()
        chip.updateBadge()
        
        let initialWidth = chip.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize).width
        XCTAssertGreaterThan(initialWidth, 0)
        
        // When count increases significantly, badge and chip expand dynamically
        chip.countBadge.text = "999+"
        chip.countBadge.invalidateIntrinsicContentSize()
        chip.invalidateIntrinsicContentSize()
        
        let expandedWidth = chip.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize).width
        XCTAssertGreaterThan(expandedWidth, initialWidth)
    }
    
    @MainActor
    func testNetworkDebugChipWindowHitTest() {
        let windowScene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first!
        let window = NetworkDebugChipWindow(windowScene: windowScene)
        window.frame = windowScene.coordinateSpace.bounds
        window.isHidden = false
        window.rootViewController?.view.layoutIfNeeded()
        
        guard let rootVC = window.rootViewController as? FloatingChipViewController else {
            XCTFail("rootViewController should be FloatingChipViewController")
            return
        }
        
        let chip = rootVC.chipView
        XCTAssertFalse(chip.frame.isEmpty, "chip.frame should not be empty")
        
        let pointInsideChip = CGPoint(x: chip.frame.midX, y: chip.frame.midY)
        let hitView = window.hitTest(pointInsideChip, with: nil)
        XCTAssertEqual(hitView, chip, "Tapping inside chip should hit chipView directly")
        
        let pointOutsideChip = CGPoint(x: 10, y: 10)
        let hitOutside = window.hitTest(pointOutsideChip, with: nil)
        XCTAssertNil(hitOutside, "Tapping outside chip should return nil (pass-through)")
    }
}
#endif
