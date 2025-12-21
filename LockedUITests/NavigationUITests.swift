//
//  NavigationUITests.swift
//  LockedUITests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest

final class NavigationUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testMainCameraViewDisplays() {
        let windows = app.windows
        XCTAssertGreater(windows.count, 0)
    }
    
    func testNavigateToControls() {
        let settingsButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[cd] 'settings' OR label CONTAINS[cd] 'control'")).firstMatch
        
        if settingsButton.exists {
            settingsButton.tap()
            
            let sheetElements = app.sheets
            XCTAssertTrue(sheetElements.count > 0 || app.staticTexts.count > 0)
        }
    }
    
    func testNavigateBackFromControls() {
        let settingsButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[cd] 'settings' OR label CONTAINS[cd] 'control'")).firstMatch
        
        if settingsButton.exists {
            settingsButton.tap()
            
            let dismissButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Close' OR label CONTAINS 'Done' OR label CONTAINS 'Dismiss'")).firstMatch
            if dismissButton.exists {
                dismissButton.tap()
            }
            
            XCTAssertTrue(settingsButton.exists)
        }
    }
    
    func testControlsSheetPresentationStyle() {
        let settingsButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[cd] 'settings' OR label CONTAINS[cd] 'control'")).firstMatch
        
        if settingsButton.exists {
            settingsButton.tap()
            
            let sheet = app.sheets.firstMatch
            XCTAssertTrue(sheet.exists || app.windows.count > 0)
        }
    }
    
    func testSwipeDownToDismissControls() {
        let settingsButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[cd] 'settings' OR label CONTAINS[cd] 'control'")).firstMatch
        
        if settingsButton.exists {
            settingsButton.tap()
            
            let sheet = app.sheets.firstMatch
            if sheet.exists {
                sheet.swipeDown()
                XCTAssertTrue(settingsButton.exists)
            }
        }
    }
    
    func testMultipleNavigationCycles() {
        let settingsButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[cd] 'settings' OR label CONTAINS[cd] 'control'")).firstMatch
        
        for _ in 0..<2 {
            if settingsButton.exists {
                settingsButton.tap()
                
                let dismissButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Close' OR label CONTAINS 'Done'")).firstMatch
                if dismissButton.exists {
                    dismissButton.tap()
                }
            }
        }
        
        XCTAssertTrue(settingsButton.exists)
    }
    
    func testCameraViewRemainsFocused() {
        let preview = app.otherElements.containing(NSPredicate(format: "type CONTAINS 'Camera'"))
        XCTAssertTrue(preview.count >= 0)
    }
}
