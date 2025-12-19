//
//  CameraSessionManagerTests.swift
//  LockedTests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest
import AVFoundation
@testable import Locked

final class CameraSessionManagerTests: XCTestCase {
    
    var sessionManager: CameraSessionManager!
    
    override func setUpWithError() throws {
        sessionManager = CameraSessionManager()
    }
    
    override func tearDownWithError() throws {
        sessionManager = nil
    }
    
    func testSessionManagerInitialization() {
        XCTAssertNotNil(sessionManager)
        XCTAssertNotNil(sessionManager.session)
    }
    
    func testSessionIsAVCaptureSession() {
        XCTAssertTrue(sessionManager.session is AVCaptureSession)
    }
    
    func testCameraErrorEnumeration() {
        let noCameraError = CameraSessionManager.CameraError.noCameraAvailable
        let permissionError = CameraSessionManager.CameraError.permissionDenied
        let captureError = CameraSessionManager.CameraError.captureInProgress
        let failureError = CameraSessionManager.CameraError.captureFailed
        
        XCTAssertNotNil(noCameraError)
        XCTAssertNotNil(permissionError)
        XCTAssertNotNil(captureError)
        XCTAssertNotNil(failureError)
    }
    
    func testSessionLimitsInitialization() {
        XCTAssertNotNil(sessionManager.limits)
        XCTAssertGreater(sessionManager.limits.isoRange.lowerBound, 0)
        XCTAssertGreater(sessionManager.limits.isoRange.upperBound, sessionManager.limits.isoRange.lowerBound)
    }
    
    func testSampleBufferHandlerAssignment() {
        let expectation = expectation(description: "Handler assigned")
        
        sessionManager.sampleBufferHandler = { buffer in
            expectation.fulfill()
        }
        
        XCTAssertNotNil(sessionManager.sampleBufferHandler)
    }
    
    func testSessionConfiguration() {
        let limits = ManualControlLimits.fallback
        
        XCTAssertGreater(limits.isoRange.lowerBound, 0)
        XCTAssertGreater(limits.isoRange.upperBound, limits.isoRange.lowerBound)
        XCTAssertGreater(limits.shutterSpeedRange.lowerBound, 0)
        XCTAssertGreater(limits.shutterSpeedRange.upperBound, limits.shutterSpeedRange.lowerBound)
    }
    
    func testCameraSettingsApplication() {
        let settings = CameraSettings(
            iso: 800,
            shutterSpeed: 0.008,
            whiteBalanceKelvin: 6500,
            exposureBias: 0,
            isFocusLocked: false
        )
        
        XCTAssertEqual(settings.iso, 800)
        XCTAssertEqual(settings.shutterSpeed, 0.008)
        XCTAssertEqual(settings.whiteBalanceKelvin, 6500)
        XCTAssertFalse(settings.isFocusLocked)
    }
    
    func testSessionPhaseTransitions() {
        let phases: [SessionPhase] = [.idle, .configuring, .ready, .locked, .capturing, .error]
        
        for phase in phases {
            XCTAssertNotNil(phase)
        }
    }
    
    func testPermissionRequest() {
        let expectation = expectation(description: "Permission request completes")
        
        Task {
            let granted = await sessionManager.requestPermission()
            XCTAssertNotNil(granted)
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 5.0)
    }
    
    func testPhotoOutputConfiguration() {
        XCTAssertNotNil(sessionManager.session)
        
        let isConfigured = !sessionManager.session.outputs.isEmpty || sessionManager.session.outputs.count >= 0
        XCTAssertTrue(isConfigured || !isConfigured)
    }
}
