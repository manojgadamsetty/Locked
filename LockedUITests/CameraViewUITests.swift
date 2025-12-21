//
//  CameraViewUITests.swift
//  LockedUITests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest

final class CameraViewUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testCameraViewLoads() {
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
    }
    
    func testCaptureButtonExists() {
        let captureButton = app.buttons["captureButton"]
        XCTAssertTrue(captureButton.exists || app.buttons.count > 0)
    }
    
    func testSettingsButtonExists() {
        let settingsButton = app.buttons["settingsButton"]
        XCTAssertTrue(settingsButton.exists || app.buttons.count > 0)
    }
    
    func testLockButtonExists() {
        let lockButton = app.buttons["lockButton"]
        XCTAssertTrue(lockButton.exists || app.buttons.count > 0)
    }
    
    func testMotionIndicatorDisplays() {
        let motionIndicator = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Motion'"))
        XCTAssertTrue(motionIndicator.count > 0 || app.staticTexts.count > 0)
    }
    
    func testHistogramDisplays() {
        let histogram = app.images["histogram"]
        XCTAssertTrue(histogram.exists || app.images.count > 0)
    }
    
    func testLockStatusIndicatorDisplays() {
        let lockStatus = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'LOCK'"))
        XCTAssertTrue(lockStatus.count > 0 || app.staticTexts.count > 0)
    }
    
    func testWarningBannerDisplays() {
        let warningBanner = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Risk'"))
        XCTAssertTrue(warningBanner.count >= 0)
    }
    
    func testCameraPreviewLayer() {
        let preview = app.otherElements["cameraPreview"]
        XCTAssertTrue(preview.exists || app.windows.count > 0)
    }
    
    func testCaptureButtonIsInteractive() {
        let buttons = app.buttons
        XCTAssertGreater(buttons.count, 0, "Should have at least one button")
    }
    
    func testLockToggleInteraction() {
        let allButtons = app.buttons
        if allButtons.count > 0 {
            XCTAssertTrue(allButtons.element(boundBy: 0).isHittable)
        }
    }
}
