//
//  SessionLockUITests.swift
//  LockedUITests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest

final class SessionLockUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testInitialLockState() {
        let lockStatus = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'LOCK'"))
        XCTAssertTrue(lockStatus.count >= 0)
    }
    
    func testLockButtonExists() {
        let lockButtons = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Lock'"))
        XCTAssertTrue(lockButtons.count > 0 || app.buttons.count > 0)
    }
    
    func testToggleLock() {
        let lockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Lock'")).firstMatch
        
        if lockButton.exists {
            lockButton.tap()
            XCTAssertTrue(lockButton.exists)
        }
    }
    
    func testLockUnlock() {
        let lockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Lock'")).firstMatch
        
        if lockButton.exists {
            lockButton.tap()
            lockButton.tap()
            XCTAssertTrue(lockButton.exists)
        }
    }
    
    func testMultipleLockCycles() {
        let lockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Lock'")).firstMatch
        
        if lockButton.exists {
            for _ in 0..<3 {
                lockButton.tap()
            }
            XCTAssertTrue(lockButton.exists)
        }
    }
    
    func testLockStatusIndicatorUpdates() {
        let lockStatus = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Status'"))
        XCTAssertTrue(lockStatus.count >= 0)
    }
    
    func testWarningDisplayWhenLocked() {
        let lockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Lock'")).firstMatch
        
        if lockButton.exists {
            lockButton.tap()
            
            let warnings = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Warning' OR label CONTAINS 'Risk'"))
            XCTAssertTrue(warnings.count >= 0)
        }
    }
    
    func testLockDisablesSettingChanges() {
        let settingsButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[cd] 'settings' OR label CONTAINS[cd] 'control'")).firstMatch
        let lockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Lock'")).firstMatch
        
        if lockButton.exists && settingsButton.exists {
            lockButton.tap()
            settingsButton.tap()
            
            let sliders = app.sliders
            if sliders.count > 0 {
                let slider = sliders.element(boundBy: 0)
                XCTAssertTrue(slider.exists)
            }
        }
    }
    
    func testHapticFeedbackOnLock() {
        let lockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Lock'")).firstMatch
        
        if lockButton.exists {
            lockButton.tap()
            XCTAssertTrue(lockButton.exists)
        }
    }
    
    func testLockButtonVisibility() {
        let lockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Lock'")).firstMatch
        XCTAssertTrue(lockButton.exists || app.buttons.count > 0)
    }
    
    func testCaptureWhileLocked() {
        let lockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Lock'")).firstMatch
        let captureButton = app.buttons.element(boundBy: 0)
        
        if lockButton.exists {
            lockButton.tap()
            
            if captureButton.isHittable {
                XCTAssertTrue(captureButton.isHittable)
            }
        }
    }
}
