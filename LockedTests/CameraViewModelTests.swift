//
//  CameraViewModelTests.swift
//  LockedTests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest
import Combine
@testable import Locked

final class CameraViewModelTests: XCTestCase {
    
    var viewModel: CameraViewModel!
    var cancellables: Set<AnyCancellable>!
    
    override func setUpWithError() throws {
        viewModel = CameraViewModel()
        cancellables = []
    }
    
    override func tearDownWithError() throws {
        viewModel = nil
        cancellables = nil
    }
    
    func testViewModelInitialization() {
        XCTAssertNotNil(viewModel)
    }
    
    func testInitialPhase() {
        XCTAssertEqual(viewModel.phase, .idle)
    }
    
    func testInitialSettings() {
        XCTAssertEqual(viewModel.settings.iso, 400)
        XCTAssertEqual(viewModel.settings.shutterSpeed, 0.008)
        XCTAssertEqual(viewModel.settings.whiteBalanceKelvin, 6500)
        XCTAssertEqual(viewModel.settings.exposureBias, 0)
        XCTAssertFalse(viewModel.settings.isFocusLocked)
    }
    
    func testInitialLimits() {
        XCTAssertNotNil(viewModel.limits)
        XCTAssertGreater(viewModel.limits.isoRange.lowerBound, 0)
    }
    
    func testIsSessionLocked() {
        XCTAssertFalse(viewModel.isSessionLocked)
    }
    
    func testIsCapturingInitialState() {
        XCTAssertFalse(viewModel.isCapturing)
    }
    
    func testLastPhotoDataInitialState() {
        XCTAssertNil(viewModel.lastPhotoData)
    }
    
    func testWarningsInitialState() {
        XCTAssertNotNil(viewModel.warnings)
    }
    
    func testMotionDeltaInitialState() {
        XCTAssertEqual(viewModel.motionDelta, 0)
    }
    
    func testHistogramBinsCount() {
        XCTAssertEqual(viewModel.histogramBins.count, 32)
    }
    
    func testSettingsPublisher() {
        let expectation = expectation(description: "Settings publisher emits")
        
        viewModel.$settings
            .dropFirst()
            .first()
            .sink { _ in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.settings.iso = 800
        
        waitForExpectations(timeout: 1.0)
    }
    
    func testPhasePublisher() {
        let expectation = expectation(description: "Phase publisher emits")
        
        viewModel.$phase
            .dropFirst()
            .first()
            .sink { _ in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        // Simulate phase change
        DispatchQueue.main.async {
            self.viewModel.phase = .ready
        }
        
        waitForExpectations(timeout: 1.0)
    }
    
    func testWarningsPublisher() {
        let expectation = expectation(description: "Warnings publisher emits")
        
        viewModel.$warnings
            .dropFirst()
            .first()
            .sink { _ in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.warnings = [RiskWarning(type: .consistency, message: "Test", level: .low)]
        
        waitForExpectations(timeout: 1.0)
    }
    
    func testSessionLockStateChange() {
        XCTAssertFalse(viewModel.isSessionLocked)
        
        viewModel.isSessionLocked = true
        XCTAssertTrue(viewModel.isSessionLocked)
        
        viewModel.isSessionLocked = false
        XCTAssertFalse(viewModel.isSessionLocked)
    }
    
    func testSettingsUpdate() {
        let originalISO = viewModel.settings.iso
        viewModel.settings.iso = 1600
        
        XCTAssertNotEqual(viewModel.settings.iso, originalISO)
        XCTAssertEqual(viewModel.settings.iso, 1600)
    }
    
    func testMotionDeltaUpdate() {
        XCTAssertEqual(viewModel.motionDelta, 0)
        
        viewModel.motionDelta = 15.5
        XCTAssertEqual(viewModel.motionDelta, 15.5)
    }
    
    func testHistogramUpdate() {
        let newHistogram = [Float](repeating: 0.02, count: 32)
        viewModel.histogramBins = newHistogram
        
        XCTAssertEqual(viewModel.histogramBins.count, 32)
        XCTAssertEqual(viewModel.histogramBins[0], 0.02)
    }
    
    func testCapturingStateChange() {
        XCTAssertFalse(viewModel.isCapturing)
        
        viewModel.isCapturing = true
        XCTAssertTrue(viewModel.isCapturing)
        
        viewModel.isCapturing = false
        XCTAssertFalse(viewModel.isCapturing)
    }
}
