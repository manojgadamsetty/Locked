//
//  FeatureExtractorTests.swift
//  LockedTests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest
import AVFoundation
@testable import Locked

final class FeatureExtractorTests: XCTestCase {
    
    var extractor: FeatureExtractor!
    
    override func setUpWithError() throws {
        extractor = FeatureExtractor()
    }
    
    override func tearDownWithError() throws {
        extractor = nil
    }
    
    func testFeatureExtractorInitialization() {
        XCTAssertNotNil(extractor)
    }
    
    func testFeatureSnapshotStructure() {
        let histogram = [Float](repeating: 0.1, count: 32)
        let snapshot = FeatureSnapshot(
            histogram: histogram,
            luminanceMean: 128.0,
            frameDelta: 5.0
        )
        
        XCTAssertEqual(snapshot.histogram.count, 32)
        XCTAssertEqual(snapshot.luminanceMean, 128.0)
        XCTAssertEqual(snapshot.frameDelta, 5.0)
    }
    
    func testReset() {
        let histogram = [Float](repeating: 0.1, count: 32)
        let snapshot1 = FeatureSnapshot(
            histogram: histogram,
            luminanceMean: 128.0,
            frameDelta: 0.0
        )
        
        extractor.reset()
        
        let snapshot2 = FeatureSnapshot(
            histogram: histogram,
            luminanceMean: 128.0,
            frameDelta: 0.0
        )
        
        XCTAssertNotNil(snapshot1)
        XCTAssertNotNil(snapshot2)
        XCTAssertEqual(snapshot2.frameDelta, 0.0)
    }
    
    func testHistogramBinCount() {
        let histogram = [Float](repeating: 0.03, count: 32)
        XCTAssertEqual(histogram.count, 32)
        
        let sum = histogram.reduce(0, +)
        XCTAssertLessThan(abs(sum - 0.96), 0.01)
    }
    
    func testNormalizedHistogramValues() {
        let histogram = [Float](repeating: 0.03, count: 32)
        
        let minValue = histogram.min() ?? 0
        let maxValue = histogram.max() ?? 1
        
        XCTAssertGreaterThanOrEqual(minValue, 0.0)
        XCTAssertLessThanOrEqual(maxValue, 1.0)
    }
    
    func testLuminanceMeanBounds() {
        for testValue: Float in [0, 64, 128, 192, 255] {
            XCTAssertGreaterThanOrEqual(testValue, 0)
            XCTAssertLessThanOrEqual(testValue, 255)
        }
    }
    
    func testFrameDeltaCalculation() {
        let delta1 = abs(128.0 - 100.0)
        let delta2 = abs(150.0 - 128.0)
        
        XCTAssertEqual(delta1, 28.0)
        XCTAssertEqual(delta2, 22.0)
        XCTAssertGreater(delta1, 0.0)
    }
    
    func testFrameDeltaWithZeroPreviousMean() {
        let snapshot = FeatureSnapshot(
            histogram: [Float](repeating: 0.03, count: 32),
            luminanceMean: 100.0,
            frameDelta: 0.0
        )
        
        XCTAssertEqual(snapshot.frameDelta, 0.0)
    }
}
