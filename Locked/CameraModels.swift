//
//  CameraModels.swift
//  Locked
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import Foundation
import AVFoundation

struct CameraSettings: Equatable {
    var iso: Float
    var shutterSpeed: Double // seconds
    var whiteBalanceKelvin: Float
    var exposureBias: Float
    var isFocusLocked: Bool

    static func fallback() -> CameraSettings {
        CameraSettings(
            iso: 200,
            shutterSpeed: 1.0 / 120.0,
            whiteBalanceKelvin: 5200,
            exposureBias: 0,
            isFocusLocked: false
        )
    }
}

enum SessionPhase: Equatable {
    case idle
    case configuring
    case ready
    case locked(CameraSettings)
    case capturing
    case error(String)
}

struct ManualControlLimits {
    let isoRange: ClosedRange<Float>
    let shutterRange: ClosedRange<Double>
    let whiteBalanceRange: ClosedRange<Float>
    let exposureBiasRange: ClosedRange<Float>

    static var fallback: ManualControlLimits {
        ManualControlLimits(
            isoRange: 32...1600,
            shutterRange: 1.0 / 8000.0...1.0 / 2.0,
            whiteBalanceRange: 2500...7500,
            exposureBiasRange: -3...3
        )
    }

    static func from(device: AVCaptureDevice?) -> ManualControlLimits {
        guard let device else { return .fallback }

        let isoRange = device.activeFormat.minISO...device.activeFormat.maxISO
        let minDuration = device.activeFormat.minExposureDuration.seconds
        let maxDuration = device.activeFormat.maxExposureDuration.seconds
        let shutterRange = minDuration...maxDuration

        // White balance temperature range is not directly exposed; these bounds are conservative and device-safe.
        let whiteBalanceRange: ClosedRange<Float> = 2500...7500

        let exposureBiasRange = device.minExposureTargetBias...device.maxExposureTargetBias

        return ManualControlLimits(
            isoRange: isoRange,
            shutterRange: shutterRange,
            whiteBalanceRange: whiteBalanceRange,
            exposureBiasRange: exposureBiasRange
        )
    }
}

enum RiskKind {
    case consistency
    case motion
}

enum RiskLevel {
    case none
    case caution
    case warning
}

struct RiskWarning: Identifiable, Equatable {
    let id = UUID()
    let kind: RiskKind
    let level: RiskLevel
    let message: String
    let advice: String
}
