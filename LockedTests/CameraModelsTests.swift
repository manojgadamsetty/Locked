//
//  CameraModelsTests.swift
//  LockedTests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest
@testable import Locked

final class CameraModelsTests: XCTestCase {
    
    func testCameraSettingsInitialization() {
        let settings = CameraSettings()
        
        XCTAssertEqual(settings.iso, 400)
        XCTAssertEqual(settings.shutterSpeed, 0.008)
        XCTAssertEqual(settings.whiteBalanceKelvin, 6500)
        XCTAssertEqual(settings.exposureBias, 0)
        XCTAssertFalse(settings.isFocusLocked)
    }
    
    func testCameraSettingsValues() {
        let settings = CameraSettings(
            iso: 800,
            shutterSpeed: 0.001,
            whiteBalanceKelvin: 5000,
            exposureBias: 1.0,
            isFocusLocked: true
        )
        
        XCTAssertEqual(settings.iso, 800)
        XCTAssertEqual(settings.shutterSpeed, 0.001)
        XCTAssertEqual(settings.whiteBalanceKelvin, 5000)
        XCTAssertEqual(settings.exposureBias, 1.0)
        XCTAssertTrue(settings.isFocusLocked)
    }
    
    func testSessionPhaseValues() {
        XCTAssertEqual(SessionPhase.idle, .idle)
        XCTAssertEqual(SessionPhase.configuring, .configuring)
        XCTAssertEqual(SessionPhase.ready, .ready)
        XCTAssertEqual(SessionPhase.locked, .locked)
        XCTAssertEqual(SessionPhase.capturing, .capturing)
        XCTAssertEqual(SessionPhase.error, .error)
    }
    
    func testManualControlLimits() {
        let limits = ManualControlLimits(
            isoRange: 100...3200,
            shutterSpeedRange: 0.001...0.25,
            whiteBalanceRange: 2000...10000,
            exposureBiasRange: -2...2
        )
        
        XCTAssertEqual(limits.isoRange.lowerBound, 100)
        XCTAssertEqual(limits.isoRange.upperBound, 3200)
        XCTAssertEqual(limits.shutterSpeedRange.lowerBound, 0.001)
        XCTAssertEqual(limits.shutterSpeedRange.upperBound, 0.25)
        XCTAssertEqual(limits.whiteBalanceRange.lowerBound, 2000)
        XCTAssertEqual(limits.whiteBalanceRange.upperBound, 10000)
        XCTAssertEqual(limits.exposureBiasRange.lowerBound, -2)
        XCTAssertEqual(limits.exposureBiasRange.upperBound, 2)
    }
    
    func testRiskWarningLevels() {
        let warningLow = RiskWarning(type: .consistency, message: "Low risk", level: .low)
        let warningMedium = RiskWarning(type: .motionBlur, message: "Medium risk", level: .medium)
        let warningHigh = RiskWarning(type: .consistency, message: "High risk", level: .high)
        
        XCTAssertEqual(warningLow.level, .low)
        XCTAssertEqual(warningMedium.level, .medium)
        XCTAssertEqual(warningHigh.level, .high)
    }
    
    func testRiskWarningTypes() {
        let consistencyWarning = RiskWarning(type: .consistency, message: "Test", level: .low)
        let motionWarning = RiskWarning(type: .motionBlur, message: "Test", level: .low)
        
        XCTAssertEqual(consistencyWarning.type, .consistency)
        XCTAssertEqual(motionWarning.type, .motionBlur)
    }
    
    func testManualControlLimitsFallback() {
        let fallback = ManualControlLimits.fallback
        
        XCTAssertGreater(fallback.isoRange.lowerBound, 0)
        XCTAssertGreater(fallback.isoRange.upperBound, fallback.isoRange.lowerBound)
        XCTAssertGreater(fallback.shutterSpeedRange.lowerBound, 0)
        XCTAssertGreater(fallback.shutterSpeedRange.upperBound, fallback.shutterSpeedRange.lowerBound)
    }
}
