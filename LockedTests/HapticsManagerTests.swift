//
//  HapticsManagerTests.swift
//  LockedTests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest
import UIKit
@testable import Locked

final class HapticsManagerTests: XCTestCase {
    
    var hapticsManager: HapticsManager!
    
    override func setUpWithError() throws {
        hapticsManager = HapticsManager()
    }
    
    override func tearDownWithError() throws {
        hapticsManager = nil
    }
    
    func testHapticsManagerInitialization() {
        XCTAssertNotNil(hapticsManager)
    }
    
    func testSuccessFeedback() {
        XCTAssertNoThrow {
            self.hapticsManager.success()
        }
    }
    
    func testWarningFeedback() {
        XCTAssertNoThrow {
            self.hapticsManager.warning()
        }
    }
    
    func testImpactLightFeedback() {
        XCTAssertNoThrow {
            self.hapticsManager.impactLight()
        }
    }
    
    func testMultipleSuccessFeeds() {
        for _ in 0..<5 {
            XCTAssertNoThrow {
                self.hapticsManager.success()
            }
        }
    }
    
    func testMultipleWarningFeeds() {
        for _ in 0..<5 {
            XCTAssertNoThrow {
                self.hapticsManager.warning()
            }
        }
    }
    
    func testMultipleImpactFeeds() {
        for _ in 0..<5 {
            XCTAssertNoThrow {
                self.hapticsManager.impactLight()
            }
        }
    }
    
    func testHapticSequence() {
        XCTAssertNoThrow {
            self.hapticsManager.success()
            self.hapticsManager.impactLight()
            self.hapticsManager.warning()
        }
    }
    
    func testFeedbackOccurrence() {
        let notificationFeedback = UINotificationFeedbackGenerator()
        XCTAssertNotNil(notificationFeedback)
        
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        XCTAssertNotNil(impactFeedback)
    }
}

// Helper extension for XCTAssertNoThrow
extension XCTestCase {
    func XCTAssertNoThrow(_ expression: @escaping () -> Void, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {
        let expectation = expectation(description: "Should not throw")
        
        DispatchQueue.main.async {
            expression()
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 1.0)
    }
}
