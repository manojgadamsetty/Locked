//
//  ControlsViewTests.swift
//  LockedTests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest
import SwiftUI
@testable import Locked

final class ControlsViewTests: XCTestCase {
    
    var viewModel: CameraViewModel!
    
    override func setUpWithError() throws {
        viewModel = CameraViewModel()
    }
    
    override func tearDownWithError() throws {
        viewModel = nil
    }
    
    func testControlsViewInitialization() {
        XCTAssertNotNil(viewModel)
    }
    
    func testISOControl() {
        let originalISO = viewModel.settings.iso
        viewModel.settings.iso = 800
        
        XCTAssertNotEqual(viewModel.settings.iso, originalISO)
        XCTAssertEqual(viewModel.settings.iso, 800)
    }
    
    func testShutterSpeedControl() {
        let originalShutter = viewModel.settings.shutterSpeed
        viewModel.settings.shutterSpeed = 0.001
        
        XCTAssertNotEqual(viewModel.settings.shutterSpeed, originalShutter)
        XCTAssertEqual(viewModel.settings.shutterSpeed, 0.001)
    }
    
    func testWhiteBalanceControl() {
        let originalWB = viewModel.settings.whiteBalanceKelvin
        viewModel.settings.whiteBalanceKelvin = 5000
        
        XCTAssertNotEqual(viewModel.settings.whiteBalanceKelvin, originalWB)
        XCTAssertEqual(viewModel.settings.whiteBalanceKelvin, 5000)
    }
    
    func testExposureBiasControl() {
        let originalEV = viewModel.settings.exposureBias
        viewModel.settings.exposureBias = 1.5
        
        XCTAssertNotEqual(viewModel.settings.exposureBias, originalEV)
        XCTAssertEqual(viewModel.settings.exposureBias, 1.5)
    }
    
    func testFocusLockToggle() {
        let originalFocusState = viewModel.settings.isFocusLocked
        viewModel.settings.isFocusLocked = !originalFocusState
        
        XCTAssertNotEqual(viewModel.settings.isFocusLocked, originalFocusState)
    }
    
    func testSessionLockButton() {
        XCTAssertFalse(viewModel.isSessionLocked)
        
        viewModel.isSessionLocked = true
        XCTAssertTrue(viewModel.isSessionLocked)
    }
    
    func testWarningDisplay() {
        let warning = RiskWarning(type: .consistency, message: "Test warning", level: .high)
        viewModel.warnings = [warning]
        
        XCTAssertEqual(viewModel.warnings.count, 1)
        XCTAssertEqual(viewModel.warnings[0].message, "Test warning")
    }
    
    func testMultipleWarnings() {
        let warning1 = RiskWarning(type: .consistency, message: "Warning 1", level: .low)
        let warning2 = RiskWarning(type: .motionBlur, message: "Warning 2", level: .medium)
        let warning3 = RiskWarning(type: .consistency, message: "Warning 3", level: .high)
        
        viewModel.warnings = [warning1, warning2, warning3]
        
        XCTAssertEqual(viewModel.warnings.count, 3)
    }
    
    func testControlLimitsDisplay() {
        XCTAssertGreater(viewModel.limits.isoRange.lowerBound, 0)
        XCTAssertGreater(viewModel.limits.isoRange.upperBound, viewModel.limits.isoRange.lowerBound)
        XCTAssertGreater(viewModel.limits.shutterSpeedRange.lowerBound, 0)
        XCTAssertGreater(viewModel.limits.shutterSpeedRange.upperBound, viewModel.limits.shutterSpeedRange.lowerBound)
    }
    
    func testSettingsStateConsistency() {
        let testISO: Float = 1600
        let testShutter: Float = 0.004
        let testWB: Float = 7000
        let testEV: Float = 0.5
        
        viewModel.settings.iso = testISO
        viewModel.settings.shutterSpeed = testShutter
        viewModel.settings.whiteBalanceKelvin = testWB
        viewModel.settings.exposureBias = testEV
        
        XCTAssertEqual(viewModel.settings.iso, testISO)
        XCTAssertEqual(viewModel.settings.shutterSpeed, testShutter)
        XCTAssertEqual(viewModel.settings.whiteBalanceKelvin, testWB)
        XCTAssertEqual(viewModel.settings.exposureBias, testEV)
    }
}
