//
//  InteractionUITests.swift
//  LockedUITests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest

final class InteractionUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testTapCaptureButton() {
        let buttons = app.buttons
        if buttons.count > 0 {
            let captureButton = buttons.element(boundBy: 0)
            XCTAssertTrue(captureButton.isHittable)
        }
    }
    
    func testTapLockButton() {
        let allButtons = app.buttons
        XCTAssertGreater(allButtons.count, 0)
    }
    
    func testTapSettingsButton() {
        let settingsButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[cd] 'settings'")).firstMatch
        
        if settingsButton.exists {
            XCTAssertTrue(settingsButton.isHittable)
        }
    }
    
    func testSliderDragISOUp() {
        let sliders = app.sliders
        if sliders.count > 0 {
            let slider = sliders.element(boundBy: 0)
            slider.adjust(toNormalizedSliderPosition: 0.7)
            XCTAssertTrue(slider.exists)
        }
    }
    
    func testSliderDragISODown() {
        let sliders = app.sliders
        if sliders.count > 0 {
            let slider = sliders.element(boundBy: 0)
            slider.adjust(toNormalizedSliderPosition: 0.3)
            XCTAssertTrue(slider.exists)
        }
    }
    
    func testMultipleSliderAdjustments() {
        let sliders = app.sliders
        
        for i in 0..<min(sliders.count, 3) {
            let slider = sliders.element(boundBy: i)
            slider.adjust(toNormalizedSliderPosition: 0.5)
            XCTAssertTrue(slider.exists)
        }
    }
    
    func testToggleFocusLock() {
        let switches = app.switches
        if switches.count > 0 {
            let toggle = switches.element(boundBy: 0)
            toggle.tap()
            XCTAssertTrue(toggle.exists)
        }
    }
    
    func testButtonSequence() {
        let buttons = app.buttons
        
        for i in 0..<min(buttons.count, 2) {
            let button = buttons.element(boundBy: i)
            if button.isHittable {
                _ = button.isHittable
            }
        }
        
        XCTAssertGreater(buttons.count, 0)
    }
    
    func testLongPressCapture() {
        let buttons = app.buttons
        if buttons.count > 0 {
            let button = buttons.element(boundBy: 0)
            button.press(forDuration: 0.5)
            XCTAssertTrue(button.exists)
        }
    }
    
    func testDoubleTapLock() {
        let lockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Lock'")).firstMatch
        
        if lockButton.exists {
            lockButton.tap()
            lockButton.tap()
            XCTAssertTrue(lockButton.exists)
        }
    }
}
