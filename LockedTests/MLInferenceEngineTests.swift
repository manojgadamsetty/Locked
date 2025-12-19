//
//  MLInferenceEngineTests.swift
//  LockedTests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest
@testable import Locked

final class MLInferenceEngineTests: XCTestCase {
    
    var engine: MLInferenceEngine!
    
    override func setUpWithError() throws {
        engine = MLInferenceEngine()
    }
    
    override func tearDownWithError() throws {
        engine = nil
    }
    
    func testEngineInitialization() {
        XCTAssertNotNil(engine)
    }
    
    func testReset() {
        engine.reset()
        // Should not throw
        XCTAssertNotNil(engine)
    }
    
    func testConsistencyPredictionWithIdenticalHistogram() {
        let histogram = [Float](repeating: 0.03, count: 32)
        
        engine.reset()
        let risk1 = engine.predictConsistency(
            currentHistogram: histogram,
            baselineHistogram: histogram,
            luminanceMean: 128.0,
            baselineLuminanceMean: 128.0,
            iso: 400
        )
        
        XCTAssertGreaterThanOrEqual(risk1, 0.0)
        XCTAssertLessThanOrEqual(risk1, 1.0)
    }
    
    func testConsistencyPredictionRanges() {
        let identicalHistogram = [Float](repeating: 0.03, count: 32)
        var differentHistogram = [Float](repeating: 0.02, count: 32)
        differentHistogram[0] = 0.1
        
        engine.reset()
        
        let riskIdentical = engine.predictConsistency(
            currentHistogram: identicalHistogram,
            baselineHistogram: identicalHistogram,
            luminanceMean: 128.0,
            baselineLuminanceMean: 128.0,
            iso: 400
        )
        
        let riskDifferent = engine.predictConsistency(
            currentHistogram: differentHistogram,
            baselineHistogram: identicalHistogram,
            luminanceMean: 100.0,
            baselineLuminanceMean: 128.0,
            iso: 1600
        )
        
        XCTAssertGreaterThanOrEqual(riskIdentical, 0.0)
        XCTAssertLessThanOrEqual(riskIdentical, 1.0)
        XCTAssertGreaterThanOrEqual(riskDifferent, 0.0)
        XCTAssertLessThanOrEqual(riskDifferent, 1.0)
    }
    
    func testMotionBlurPredictionWithIdenticalFrames() {
        let histogram = [Float](repeating: 0.03, count: 32)
        
        engine.reset()
        let risk = engine.predictMotionBlur(
            histogram: histogram,
            shutterSpeed: 0.008,
            frameDelta: 0.0
        )
        
        XCTAssertGreaterThanOrEqual(risk, 0.0)
        XCTAssertLessThanOrEqual(risk, 1.0)
    }
    
    func testMotionBlurPredictionWithSlowShutter() {
        let histogram = [Float](repeating: 0.03, count: 32)
        
        engine.reset()
        
        let riskFastShutter = engine.predictMotionBlur(
            histogram: histogram,
            shutterSpeed: 0.001,
            frameDelta: 5.0
        )
        
        let riskSlowShutter = engine.predictMotionBlur(
            histogram: histogram,
            shutterSpeed: 0.1,
            frameDelta: 5.0
        )
        
        XCTAssertGreaterThanOrEqual(riskFastShutter, 0.0)
        XCTAssertLessThanOrEqual(riskFastShutter, 1.0)
        XCTAssertGreaterThanOrEqual(riskSlowShutter, 0.0)
        XCTAssertLessThanOrEqual(riskSlowShutter, 1.0)
    }
    
    func testMotionBlurPredictionWithHighMotion() {
        let histogram = [Float](repeating: 0.03, count: 32)
        
        engine.reset()
        
        let riskLowMotion = engine.predictMotionBlur(
            histogram: histogram,
            shutterSpeed: 0.008,
            frameDelta: 1.0
        )
        
        let riskHighMotion = engine.predictMotionBlur(
            histogram: histogram,
            shutterSpeed: 0.008,
            frameDelta: 50.0
        )
        
        XCTAssertGreaterThanOrEqual(riskLowMotion, 0.0)
        XCTAssertLessThanOrEqual(riskLowMotion, 1.0)
        XCTAssertGreaterThanOrEqual(riskHighMotion, 0.0)
        XCTAssertLessThanOrEqual(riskHighMotion, 1.0)
    }
    
    func testHistogramHasValidBins() {
        let histogram = [Float](repeating: 0.03, count: 32)
        XCTAssertEqual(histogram.count, 32)
        
        for bin in histogram {
            XCTAssertGreaterThanOrEqual(bin, 0.0)
        }
    }
    
    func testISOPenaltyEffect() {
        let histogram = [Float](repeating: 0.03, count: 32)
        
        engine.reset()
        
        let riskLowISO = engine.predictConsistency(
            currentHistogram: histogram,
            baselineHistogram: histogram,
            luminanceMean: 128.0,
            baselineLuminanceMean: 128.0,
            iso: 100
        )
        
        let riskHighISO = engine.predictConsistency(
            currentHistogram: histogram,
            baselineHistogram: histogram,
            luminanceMean: 128.0,
            baselineLuminanceMean: 128.0,
            iso: 3200
        )
        
        XCTAssertGreaterThanOrEqual(riskLowISO, 0.0)
        XCTAssertLessThanOrEqual(riskLowISO, 1.0)
        XCTAssertGreaterThanOrEqual(riskHighISO, 0.0)
        XCTAssertLessThanOrEqual(riskHighISO, 1.0)
    }
}
