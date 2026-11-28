//
//  moviedbUITests.swift
//  moviedbUITests
//
//  Created by Bagas on 27/11/26.
//

import XCTest

final class moviedbUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    override func tearDownWithError() throws {
    }

    @MainActor
    func testAppLaunch() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.tabBars.buttons["Genres"].waitForExistence(timeout: 5))
    }
}
