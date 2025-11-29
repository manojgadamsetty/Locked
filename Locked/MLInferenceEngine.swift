//
//  MLInferenceEngine.swift
//  Locked
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import Foundation
import Accelerate

struct MLRiskOutputs {
    let consistencyScore: Float?
    let motionBlurScore: Float?
}

/// ML inference engine using heuristic-based risk models
/// Replace with Core ML models once trained
final class MLInferenceEngine {
    private var baselineHistogram: [Float]?
    private var baselineLuminance: Float?
    
    func predictConsistency(features: FeatureSnapshot, settings: CameraSettings) -> Float? {
        // Heuristic model: compare current frame histogram to baseline
        // Real model would use: histogram delta, ISO delta, exposure delta, time-series features
        
        if baselineHistogram == nil {
            baselineHistogram = features.histogram
            baselineLuminance = features.luminanceMean
            return 0.0 // First frame, no risk
        }
        
        guard let baseline = baselineHistogram else { return nil }
        
        // Compute histogram divergence (simplified KL-divergence)
        var divergence: Float = 0.0
        for (current, base) in zip(features.histogram, baseline) {
            if base > 0.001 && current > 0.001 {
                divergence += current * log(current / base)
            }
        }
        
        // Luminance change factor
        let luminanceDelta = abs(features.luminanceMean - (baselineLuminance ?? features.luminanceMean))
        let luminanceFactor = min(luminanceDelta / 50.0, 1.0)
        
        // ISO penalty (higher ISO = more noise = less consistent)
        let isoPenalty = max(0, (settings.iso - 800) / 1600.0)
        
        // Combine factors
        let rawScore = (divergence * 0.5 + luminanceFactor * 0.3 + isoPenalty * 0.2)
        let normalizedScore = min(max(rawScore, 0.0), 1.0)
        
        return normalizedScore
    }

    func predictMotionBlur(features: FeatureSnapshot, settings: CameraSettings) -> Float? {
        // Heuristic model: shutter speed + frame delta + edge strength
        // Real model would use: gyroscope data, edge analysis, optical flow
        
        // Shutter speed risk (slower = higher risk)
        let shutterRisk: Float
        if settings.shutterSpeed > 1.0 / 30.0 {
            shutterRisk = Float(min((settings.shutterSpeed * 30.0), 1.0))
        } else {
            shutterRisk = 0.1
        }
        
        // Frame motion delta risk
        let motionRisk = min(features.frameDelta / 15.0, 1.0)
        
        // Histogram variance (sharp edges show high variance)
        let histogramVariance = calculateVariance(features.histogram)
        let edgeStrength = min(histogramVariance * 2.0, 1.0)
        let lowEdgeRisk = max(0, 0.8 - edgeStrength) // Low edges = harder to detect blur
        
        // Weighted combination
        let rawScore = (shutterRisk * 0.5 + motionRisk * 0.35 + lowEdgeRisk * 0.15)
        let normalizedScore = min(max(rawScore, 0.0), 1.0)
        
        return normalizedScore
    }
    
    func reset() {
        baselineHistogram = nil
        baselineLuminance = nil
    }
    
    private func calculateVariance(_ values: [Float]) -> Float {
        guard !values.isEmpty else { return 0 }
        let mean = values.reduce(0, +) / Float(values.count)
        let squaredDiffs = values.map { pow($0 - mean, 2) }
        return squaredDiffs.reduce(0, +) / Float(values.count)
    }
}
