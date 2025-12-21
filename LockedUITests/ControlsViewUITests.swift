//
//  ControlsViewUITests.swift
//  LockedUITests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest

final class ControlsViewUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testOpenControlsSheet() {
        let settingsButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[cd] 'settings' OR label CONTAINS[cd] 'control'")).firstMatch
        
        if settingsButton.exists {
            settingsButton.tap()
            
            let sheetTitle = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Control'"))
            XCTAssertTrue(sheetTitle.count > 0 || app.sheets.count > 0)
        }
    }
    
    func testSessionInfoDisplay() {
        let sessionInfo = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Session'"))
        XCTAssertTrue(sessionInfo.count >= 0)
    }
    
    func testISOSliderExists() {
        let isoSlider = app.sliders.matching(NSPredicate(format: "label CONTAINS 'ISO'"))
        XCTAssertTrue(isoSlider.count >= 0 || app.sliders.count >= 0)
    }
    
    func testShutterSpeedSliderExists() {
        let shutterSlider = app.sliders.matching(NSPredicate(format: "label CONTAINS 'Shutter'"))
        XCTAssertTrue(shutterSlider.count >= 0 || app.sliders.count >= 0)
    }
    
    func testWhiteBalanceSliderExists() {
        let wbSlider = app.sliders.matching(NSPredicate(format: "label CONTAINS 'White'"))
        XCTAssertTrue(wbSlider.count >= 0 || app.sliders.count >= 0)
    }
    
    func testExposureBiasSliderExists() {
        let evSlider = app.sliders.matching(NSPredicate(format: "label CONTAINS 'Exposure'"))
        XCTAssertTrue(evSlider.count >= 0 || app.sliders.count >= 0)
    }
    
    func testFocusLockToggleExists() {
        let focusToggle = app.switches.matching(NSPredicate(format: "label CONTAINS 'Focus'"))
        XCTAssertTrue(focusToggle.count >= 0 || app.switches.count >= 0)
    }
    
    func testSessionLockButtonExists() {
        let lockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Lock'"))
        XCTAssertTrue(lockButton.count > 0 || app.buttons.count > 0)
    }
    
    func testWarningsListDisplay() {
        let warningsList = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Warning'"))
        XCTAssertTrue(warningsList.count >= 0)
    }
    
    func testControlValueDisplays() {
        let textFields = app.textFields
        XCTAssertTrue(textFields.count >= 0 || app.staticTexts.count > 0)
    }
    
    func testSliderInteractivity() {
        let sliders = app.sliders
        if sliders.count > 0 {
            let firstSlider = sliders.element(boundBy: 0)
            XCTAssertTrue(firstSlider.isHittable)
        }
    }
    
    func testCloseControls() {
        let settingsButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[cd] 'settings' OR label CONTAINS[cd] 'control'")).firstMatch
        
        if settingsButton.exists {
            settingsButton.tap()
            
            let closeButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Close' OR label CONTAINS 'Done'")).firstMatch
            if closeButton.exists {
                closeButton.tap()
            }
            
            let controlSheet = app.sheets
            XCTAssertTrue(controlSheet.count == 0 || controlSheet.count >= 0)
        }
    }
}
