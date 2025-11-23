//
//  CameraSessionManager.swift
//  Locked
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import AVFoundation
import OSLog

final class CameraSessionManager: NSObject {
    let session = AVCaptureSession()

    private let logger = Logger(subsystem: "com.locked.app", category: "CameraSessionManager")
    private let sessionQueue = DispatchQueue(label: "com.locked.session.queue", qos: .userInitiated)

    private var videoInput: AVCaptureDeviceInput?
    private let photoOutput = AVCapturePhotoOutput()
    private let videoOutput = AVCaptureVideoDataOutput()

    private var photoContinuation: CheckedContinuation<Data, Error>?
    var sampleBufferHandler: ((CMSampleBuffer) -> Void)?

    private(set) var limits: ManualControlLimits = .fallback

    func requestPermission() async -> Bool {
        await AVCaptureDevice.requestAccess(for: .video)
    }

    func configureSession() async throws -> ManualControlLimits {
        // Verify authorization status synchronously before async work
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        guard status == .authorized else {
            logger.warning("Camera authorization not granted: \(status.rawValue)")
            throw CameraError.permissionDenied
        }
        
        logger.info("Starting camera session configuration")
        
        return try await withCheckedThrowingContinuation { continuation in
            sessionQueue.async {
                do {
                    self.session.beginConfiguration()
                    defer { self.session.commitConfiguration() }
                    
                    self.session.sessionPreset = .photo

                    guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
                        self.logger.error("No camera device available")
                        throw CameraError.noCameraAvailable
                    }

                    let deviceInput = try AVCaptureDeviceInput(device: device)
                    if self.session.canAddInput(deviceInput) {
                        self.session.addInput(deviceInput)
                        self.videoInput = deviceInput
                        self.logger.info("Added video input")
                    } else {
                        self.logger.error("Cannot add video input")
                        throw CameraError.noCameraAvailable
                    }

                    if self.session.canAddOutput(self.photoOutput) {
                        self.session.addOutput(self.photoOutput)
                        self.photoOutput.isHighResolutionCaptureEnabled = true
                        self.logger.info("Added photo output")
                    }

                    self.videoOutput.alwaysDiscardsLateVideoFrames = true
                    self.videoOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarFullRange]
                    if self.session.canAddOutput(self.videoOutput) {
                        self.session.addOutput(self.videoOutput)
                        self.videoOutput.setSampleBufferDelegate(self, queue: self.sessionQueue)
                        self.logger.info("Added video output")
                    }

                    self.limits = ManualControlLimits.from(device: device)
                    self.logger.info("Session configuration complete")
                    continuation.resume(returning: self.limits)
                } catch {
                    self.logger.error("Session configuration failed: \(error.localizedDescription)")
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    func startSession() async {
        await withCheckedContinuation { continuation in
            sessionQueue.async {
                guard !self.session.isRunning else {
                    continuation.resume()
                    return
                }
                
                // Only start if we have inputs configured
                guard !self.session.inputs.isEmpty else {
                    self.logger.warning("Attempted to start session without inputs")
                    continuation.resume()
                    return
                }
                
                self.session.startRunning()
                continuation.resume()
            }
        }
    }

    func stopSession() {
        sessionQueue.async {
            if self.session.isRunning {
                self.session.stopRunning()
            }
        }
    }

    func capturePhoto() async throws -> Data {
        try await withCheckedThrowingContinuation { continuation in
            sessionQueue.async {
                guard self.photoContinuation == nil else {
                    continuation.resume(throwing: CameraError.captureInProgress)
                    return
                }

                let settings = AVCapturePhotoSettings()
                settings.isHighResolutionPhotoEnabled = true
                settings.flashMode = .off

                self.photoContinuation = continuation
                self.photoOutput.capturePhoto(with: settings, delegate: self)
            }
        }
    }

    func apply(settings: CameraSettings) async throws {
        try await withCheckedThrowingContinuation { continuation in
            sessionQueue.async {
                do {
                    guard let device = self.videoInput?.device else {
                        throw CameraError.noCameraAvailable
                    }

                    try device.lockForConfiguration()

                    // Exposure
                    if device.isExposureModeSupported(.custom) {
                        let duration = CMTimeMakeWithSeconds(settings.shutterSpeed, preferredTimescale: 1_000_000_000)
                        let clampedISO = settings.iso.clamped(to: device.activeFormat.minISO...device.activeFormat.maxISO)
                        device.setExposureModeCustom(duration: duration, iso: clampedISO, completionHandler: nil)
                    }

                    // Exposure bias
                    if device.isExposureModeSupported(.locked) && device.exposureMode != .custom {
                        device.setExposureTargetBias(settings.exposureBias, completionHandler: nil)
                    } else {
                        device.setExposureTargetBias(settings.exposureBias, completionHandler: nil)
                    }

                    // White balance
                    if device.isWhiteBalanceModeSupported(.locked) {
                        let tempAndTint = AVCaptureDevice.WhiteBalanceTemperatureAndTintValues(
                            temperature: settings.whiteBalanceKelvin,
                            tint: 0
                        )
                        let gains = device.deviceWhiteBalanceGains(for: tempAndTint)
                        device.setWhiteBalanceModeLocked(with: gains, completionHandler: nil)
                    }

                    // Focus
                    if settings.isFocusLocked, device.isFocusModeSupported(.locked) {
                        device.focusMode = .locked
                    } else if device.isFocusModeSupported(.continuousAutoFocus) {
                        device.focusMode = .continuousAutoFocus
                    }

                    device.unlockForConfiguration()
                    continuation.resume(returning: ())
                } catch {
                    self.logger.error("Failed to apply settings: \(error.localizedDescription)")
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}

// MARK: - AVCapturePhotoCaptureDelegate

extension CameraSessionManager: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let continuation = photoContinuation else { return }
        photoContinuation = nil

        if let error {
            continuation.resume(throwing: error)
            return
        }

        guard let data = photo.fileDataRepresentation() else {
            continuation.resume(throwing: CameraError.captureFailed)
            return
        }

        continuation.resume(returning: data)
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension CameraSessionManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        sampleBufferHandler?(sampleBuffer)
    }
}

extension CameraSessionManager {
    enum CameraError: Error {
        case noCameraAvailable
        case permissionDenied
        case captureInProgress
        case captureFailed
    }
}

private extension Float {
    func clamped(to range: ClosedRange<Float>) -> Float {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
