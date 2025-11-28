//
//  FeatureExtractor.swift
//  Locked
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import Foundation
import AVFoundation

struct FeatureSnapshot {
    let histogram: [Float]
    let luminanceMean: Float
    let frameDelta: Float
}

final class FeatureExtractor {
    private let bins = 32
    private var previousMean: Float?

    func reset() {
        previousMean = nil
    }

    func process(sampleBuffer: CMSampleBuffer) -> FeatureSnapshot? {
        guard let pixelBuffer = sampleBuffer.imageBuffer else { return nil }
        CVPixelBufferLockBaseAddress(pixelBuffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, .readOnly) }

        let width = CVPixelBufferGetWidthOfPlane(pixelBuffer, 0)
        let height = CVPixelBufferGetHeightOfPlane(pixelBuffer, 0)
        guard let baseAddress = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 0) else { return nil }

        let count = width * height
        let pointer = baseAddress.assumingMemoryBound(to: UInt8.self)
        let buffer = UnsafeBufferPointer(start: pointer, count: count)

        var histogram = [Float](repeating: 0, count: bins)
        var sum: Float = 0

        for value in buffer {
            let bin = Int((Float(value) / 255.0) * Float(bins - 1))
            histogram[bin] += 1
            sum += Float(value)
        }

        let mean = sum / Float(count)
        let delta: Float
        if let previous = previousMean {
            delta = abs(mean - previous)
        } else {
            delta = 0
        }
        previousMean = mean

        let normalizedHistogram = histogram.map { $0 / Float(count) }

        return FeatureSnapshot(
            histogram: normalizedHistogram,
            luminanceMean: mean,
            frameDelta: delta
        )
    }
}
