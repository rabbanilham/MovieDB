import XCTest
import WebKit
@testable import moviedb

final class TrailerPlayerTests: XCTestCase {
    @MainActor
    func testTrailerPlayerInitializationAndUI() {
        let vc = TrailerPlayerViewController(videoKey: "8ugaeA-nMTc", videoTitle: "Iron Man Trailer")
        _ = vc.view
        
        XCTAssertEqual(vc.title, "Iron Man Trailer")
        XCTAssertNotNil(vc.navigationItem.leftBarButtonItem)
        XCTAssertNotNil(vc.navigationItem.rightBarButtonItem)
        XCTAssertEqual(vc.navigationItem.leftBarButtonItem?.title, "Close")
    }
}
