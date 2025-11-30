//
//  CameraViewModel.swift
//  Locked
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import Foundation
import AVFoundation
import Photos
import Combine

@MainActor
final class CameraViewModel: ObservableObject {
    @Published var phase: SessionPhase = .idle
    @Published var settings: CameraSettings = CameraSettings.fallback()
    @Published var limits: ManualControlLimits = .fallback
    @Published var warnings: [RiskWarning] = []
    @Published var histogram: [Float] = Array(repeating: 0, count: 32)
    @Published var motionDelta: Float = 0
    @Published var permissionGranted: Bool = false
    @Published var saveInFlight: Bool = false
    @Published var lastSaveError: String?

    var session: AVCaptureSession { sessionManager.session }

    private let sessionManager = CameraSessionManager()
    private let riskEngine = RiskAssessmentEngine()
    private let featureExtractor = FeatureExtractor()
    private let photoLibrary = PhotoLibraryManager()
    private let haptics = HapticsManager()

    private var latestSnapshot: FeatureSnapshot?

    func bootstrap() async {
        phase = .configuring
        
        // Request permission and wait for explicit grant
        let permission = await sessionManager.requestPermission()
        permissionGranted = permission

        guard permission else {
            phase = .error("Camera access is required for LOCKED. Enable access in Settings.")
            return
        }
        
        // Longer delay to ensure system camera subsystem is fully ready
        try? await Task.sleep(nanoseconds: 500_000_000) // 500ms

        do {
            limits = try await sessionManager.configureSession()
            settings.iso = min(max(settings.iso, limits.isoRange.lowerBound), limits.isoRange.upperBound)
            settings.whiteBalanceKelvin = min(max(settings.whiteBalanceKelvin, limits.whiteBalanceRange.lowerBound), limits.whiteBalanceRange.upperBound)
            settings.exposureBias = min(max(settings.exposureBias, limits.exposureBiasRange.lowerBound), limits.exposureBiasRange.upperBound)
            sessionManager.sampleBufferHandler = { [weak self] buffer in
                self?.processSampleBuffer(buffer)
            }
            
            // Brief delay to let configuration settle
            try? await Task.sleep(nanoseconds: 200_000_000) // 200ms
            
            await sessionManager.startSession()
            phase = .ready
            refreshWarnings(snapshot: nil)
        } catch {
            phase = .error("Failed to configure camera: \(error.localizedDescription)")
        }
    }

    func lockSession() {
        guard permissionGranted else {
            phase = .error("Camera permission not granted")
            return
        }
        phase = .locked(settings)
        haptics.success()
        featureExtractor.reset()
        riskEngine.resetBaseline()
        Task { [settings] in
            do {
                try await sessionManager.apply(settings: settings)
            } catch {
                await MainActor.run {
                    self.phase = .error("Could not lock settings: \(error.localizedDescription)")
                }
            }
        }
    }

    func unlockSession() {
        phase = .ready
        haptics.impactLight()
    }

    func toggleLock() {
        switch phase {
        case .locked:
            unlockSession()
        case .ready, .idle, .configuring, .capturing, .error:
            lockSession()
        }
    }

    func updateISO(_ iso: Float) {
        settings.iso = iso
        refreshWarnings(snapshot: latestSnapshot)
    }

    func updateShutter(_ shutter: Double) {
        settings.shutterSpeed = shutter
        refreshWarnings(snapshot: latestSnapshot)
    }

    func updateWhiteBalance(_ kelvin: Float) {
        settings.whiteBalanceKelvin = kelvin
    }

    func updateExposureBias(_ bias: Float) {
        settings.exposureBias = bias
        refreshWarnings(snapshot: latestSnapshot)
    }

    func toggleFocusLock(_ locked: Bool) {
        settings.isFocusLocked = locked
    }

    func capture() {
        guard isLocked else {
            phase = .error("Lock the session before capturing")
            haptics.warning()
            return
        }

        saveInFlight = true
        lastSaveError = nil
        Task {
            do {
                let data = try await sessionManager.capturePhoto()
                try await photoLibrary.save(data: data)
                await MainActor.run {
                    saveInFlight = false
                    haptics.success()
                }
            } catch {
                await MainActor.run {
                    saveInFlight = false
                    lastSaveError = error.localizedDescription
                    phase = .error("Capture failed: \(error.localizedDescription)")
                }
            }
        }
    }

    var isLocked: Bool {
        if case .locked = phase { return true }
        return false
    }

    var lockLabel: String {
        switch phase {
        case .locked:
            return "Session Locked"
        case .ready:
            return "Ready"
        case .configuring:
            return "Configuring"
        case .idle:
            return "Idle"
        case .capturing:
            return "Capturing"
        case .error:
            return "Check Settings"
        }
    }

    private func refreshWarnings(snapshot: FeatureSnapshot?) {
        warnings = riskEngine.evaluate(settings: settings, snapshot: snapshot)
    }

    private func processSampleBuffer(_ buffer: CMSampleBuffer) {
        guard let snapshot = featureExtractor.process(sampleBuffer: buffer) else { return }
        latestSnapshot = snapshot
        Task { @MainActor in
            histogram = snapshot.histogram
            motionDelta = snapshot.frameDelta
            refreshWarnings(snapshot: snapshot)
        }
    }
}

final class RiskAssessmentEngine {
    private let mlEngine = MLInferenceEngine()

    func resetBaseline() {
        mlEngine.reset()
    }

    func evaluate(settings: CameraSettings, snapshot: FeatureSnapshot?) -> [RiskWarning] {
        var results: [RiskWarning] = []

        if settings.shutterSpeed > 1.0 / 30.0 {
            results.append(RiskWarning(
                kind: .motion,
                level: .caution,
                message: "Shutter is slow; motion blur risk",
                advice: "Increase shutter speed or steady the device"
            ))
        }

        if settings.iso > 1600 {
            results.append(RiskWarning(
                kind: .consistency,
                level: .warning,
                message: "High ISO may reduce consistency",
                advice: "Lower ISO or add light"
            ))
        }

        if let snapshot {
            if snapshot.frameDelta > 6 {
                results.append(RiskWarning(
                    kind: .motion,
                    level: .caution,
                    message: "Recent motion detected",
                    advice: "Hold steady or increase shutter speed"
                ))
            }

            if let score = mlEngine.predictMotionBlur(features: snapshot, settings: settings), score > 0.5 {
                results.append(RiskWarning(
                    kind: .motion,
                    level: score > 0.75 ? .warning : .caution,
                    message: "Motion blur risk: \(Int(score * 100))%",
                    advice: "Stabilize device or increase shutter speed"
                ))
            }

            if let score = mlEngine.predictConsistency(features: snapshot, settings: settings), score > 0.4 {
                results.append(RiskWarning(
                    kind: .consistency,
                    level: score > 0.7 ? .warning : .caution,
                    message: "Consistency drift: \(Int(score * 100))%",
                    advice: "Lighting changed; consider re-locking session"
                ))
            }
        }

        return results
    }
}
