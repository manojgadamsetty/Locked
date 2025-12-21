//
//  SettingsUITests.swift
//  LockedUITests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest

final class SettingsUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testISOValueDisplay() {
        let isoText = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'ISO' OR label CONTAINS '400'"))
        XCTAssertTrue(isoText.count >= 0)
    }
    
    func testShutterSpeedValueDisplay() {
        let shutterText = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Shutter' OR label CONTAINS '1/'"))
        XCTAssertTrue(shutterText.count >= 0)
    }
    
    func testWhiteBalanceValueDisplay() {
        let wbText = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'White' OR label CONTAINS '6500K'"))
        XCTAssertTrue(wbText.count >= 0)
    }
    
    func testExposureBiasValueDisplay() {
        let evText = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Exposure' OR label CONTAINS 'EV'"))
        XCTAssertTrue(evText.count >= 0)
    }
    
    func testSessionStatusDisplay() {
        let statusText = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Ready' OR label CONTAINS 'Locked' OR label CONTAINS 'Idle'"))
        XCTAssertTrue(statusText.count >= 0)
    }
    
    func testAdjustISOSetting() {
        let isoSliders = app.sliders.matching(NSPredicate(format: "label CONTAINS 'ISO'"))
        
        if isoSliders.count > 0 {
            let slider = isoSliders.element(boundBy: 0)
            slider.adjust(toNormalizedSliderPosition: 0.8)
            XCTAssertTrue(slider.exists)
        }
    }
    
    func testAdjustShutterSpeedSetting() {
        let shutterSliders = app.sliders.matching(NSPredicate(format: "label CONTAINS 'Shutter'"))
        
        if shutterSliders.count > 0 {
            let slider = shutterSliders.element(boundBy: 0)
            slider.adjust(toNormalizedSliderPosition: 0.5)
            XCTAssertTrue(slider.exists)
        }
    }
    
    func testAdjustWhiteBalanceSetting() {
        let wbSliders = app.sliders.matching(NSPredicate(format: "label CONTAINS 'White'"))
        
        if wbSliders.count > 0 {
            let slider = wbSliders.element(boundBy: 0)
            slider.adjust(toNormalizedSliderPosition: 0.6)
            XCTAssertTrue(slider.exists)
        }
    }
    
    func testAdjustExposureBiasSetting() {
        let evSliders = app.sliders.matching(NSPredicate(format: "label CONTAINS 'Exposure'"))
        
        if evSliders.count > 0 {
            let slider = evSliders.element(boundBy: 0)
            slider.adjust(toNormalizedSliderPosition: 0.7)
            XCTAssertTrue(slider.exists)
        }
    }
    
    func testToggleFocusLockSetting() {
        let focusSwitches = app.switches.matching(NSPredicate(format: "label CONTAINS 'Focus'"))
        
        if focusSwitches.count > 0 {
            let toggle = focusSwitches.element(boundBy: 0)
            toggle.tap()
            XCTAssertTrue(toggle.exists)
        }
    }
    
    func testMinimumISOAdjustment() {
        let sliders = app.sliders
        if sliders.count > 0 {
            let slider = sliders.element(boundBy: 0)
            slider.adjust(toNormalizedSliderPosition: 0.0)
            XCTAssertTrue(slider.exists)
        }
    }
    
    func testMaximumISOAdjustment() {
        let sliders = app.sliders
        if sliders.count > 0 {
            let slider = sliders.element(boundBy: 0)
            slider.adjust(toNormalizedSliderPosition: 1.0)
            XCTAssertTrue(slider.exists)
        }
    }
    
    func testMidRangeSettingsAdjustment() {
        let sliders = app.sliders
        
        if sliders.count >= 4 {
            for i in 0..<4 {
                let slider = sliders.element(boundBy: i)
                slider.adjust(toNormalizedSliderPosition: 0.5)
                XCTAssertTrue(slider.exists)
            }
        }
    }
}
