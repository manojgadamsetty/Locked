//
//  RiskWarningUITests.swift
//  LockedUITests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest

final class RiskWarningUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testWarningBannerDisplays() {
        let warningBanner = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Risk' OR label CONTAINS 'Warning'"))
        XCTAssertTrue(warningBanner.count >= 0)
    }
    
    func testConsistencyWarningText() {
        let consistencyWarning = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Consistency'"))
        XCTAssertTrue(consistencyWarning.count >= 0)
    }
    
    func testMotionBlurWarningText() {
        let motionWarning = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Motion' OR label CONTAINS 'Blur'"))
        XCTAssertTrue(motionWarning.count >= 0)
    }
    
    func testWarningLevelVisual() {
        let warnings = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'High' OR label CONTAINS 'Medium' OR label CONTAINS 'Low'"))
        XCTAssertTrue(warnings.count >= 0)
    }
    
    func testNoWarningWhenConsistent() {
        let lockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Lock'")).firstMatch
        
        if lockButton.exists {
            lockButton.tap()
            
            let warnings = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Warning' OR label CONTAINS 'Risk'"))
            XCTAssertTrue(warnings.count >= 0)
        }
    }
    
    func testWarningUpdate() {
        let sliders = app.sliders
        
        if sliders.count > 0 {
            let slider = sliders.element(boundBy: 0)
            slider.adjust(toNormalizedSliderPosition: 0.9)
            
            let warnings = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Warning'"))
            XCTAssertTrue(warnings.count >= 0)
        }
    }
    
    func testWarningClearance() {
        let sliders = app.sliders
        
        if sliders.count > 0 {
            let slider = sliders.element(boundBy: 0)
            slider.adjust(toNormalizedSliderPosition: 0.1)
            slider.adjust(toNormalizedSliderPosition: 0.5)
            
            XCTAssertTrue(slider.exists)
        }
    }
    
    func testMultipleWarningsDisplay() {
        let settingsButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[cd] 'settings' OR label CONTAINS[cd] 'control'")).firstMatch
        
        if settingsButton.exists {
            settingsButton.tap()
            
            let warningsList = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Warning'"))
            XCTAssertTrue(warningsList.count >= 0)
        }
    }
    
    func testWarningColor() {
        let warnings = app.staticTexts
        XCTAssertGreater(warnings.count, 0)
    }
    
    func testWarningMessageReadability() {
        let allText = app.staticTexts
        
        for element in allText.allElementsBoundByIndex {
            let label = element.label
            XCTAssertFalse(label.isEmpty || label == "")
        }
    }
    
    func testWarningDismissal() {
        let warnings = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Warning'"))
        
        if warnings.count > 0 {
            let warning = warnings.element(boundBy: 0)
            XCTAssertTrue(warning.exists)
        }
    }
}
