//
//  ContentView.swift
//  Locked
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import SwiftUI
import AVFoundation
import UIKit

struct ContentView: View {
    @StateObject private var viewModel = CameraViewModel()
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var showControls = false

    var body: some View {
        ZStack(alignment: .bottom) {
            CameraPreviewView(session: viewModel.session)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()
                
                cameraOverlay
            }

            if !viewModel.permissionGranted {
                permissionPrompt
            }
        }
        .sheet(isPresented: $showControls) {
            ControlsView(viewModel: viewModel)
        }
        .task {
            await viewModel.bootstrap()
        }
        .onChange(of: viewModel.phase) { phase in
            if case .error(let message) = phase {
                errorMessage = message
                showErrorAlert = true
            }
        }
        .alert("Camera Issue", isPresented: $showErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }

    private var cameraOverlay: some View {
        VStack(spacing: 0) {
            // Top status bar
            HStack(spacing: 12) {
                Button(action: { showControls = true }) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.title3)
                        .foregroundColor(.white)
                        .padding(12)
                        .background(Color.black.opacity(0.3))
                        .clipShape(Circle())
                }
                
                Spacer()
                
                if viewModel.isLocked {
                    HStack(spacing: 6) {
                        Image(systemName: "lock.fill")
                        Text("Locked")
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.green.opacity(0.9))
                    .clipShape(Capsule())
                }
                
                Spacer()
                
                // Motion indicator
                Text("Δ\(Int(viewModel.motionDelta))")
                    .font(.caption.monospacedDigit())
                    .foregroundColor(.white)
                    .padding(12)
                    .background(Color.black.opacity(0.3))
                    .clipShape(Circle())
            }
            .padding(.horizontal, 20)
            .padding(.top, 60)
            
            Spacer()
            
            // Warning banner if any
            if let warning = viewModel.warnings.first {
                HStack(spacing: 10) {
                    Image(systemName: warning.level == .warning ? "exclamationmark.triangle.fill" : "exclamationmark.circle.fill")
                        .foregroundColor(warning.level == .warning ? .yellow : .orange)
                    Text(warning.message)
                        .font(.caption.weight(.medium))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                .padding(.bottom, 20)
            }
            
            // Bottom controls
            HStack(spacing: 40) {
                // Histogram preview
                Button(action: { showControls = true }) {
                    VStack(spacing: 4) {
                        MiniHistogram(bins: viewModel.histogram)
                            .frame(width: 60, height: 30)
                        Text("Stats")
                            .font(.caption2)
                            .foregroundColor(.white)
                    }
                }
                
                // Capture button
                CaptureButton(action: viewModel.capture, enabled: viewModel.isLocked && !viewModel.saveInFlight)
                
                // Lock toggle
                Button(action: viewModel.toggleLock) {
                    VStack(spacing: 4) {
                        Image(systemName: viewModel.isLocked ? "lock.fill" : "lock.open")
                            .font(.title2)
                            .foregroundColor(viewModel.isLocked ? .green : .orange)
                            .frame(width: 44, height: 44)
                            .background(Color.black.opacity(0.3))
                            .clipShape(Circle())
                        Text(viewModel.isLocked ? "Locked" : "Lock")
                            .font(.caption2)
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
            
            // Save status
            if viewModel.saveInFlight {
                HStack(spacing: 8) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    Text("Saving...")
                        .font(.caption)
                        .foregroundColor(.white)
                }
                .padding(10)
                .background(Color.black.opacity(0.6))
                .clipShape(Capsule())
                .padding(.bottom, 10)
            }
        }
    }
    
    private var permissionPrompt: some View {
        VStack(spacing: 14) {
            Image(systemName: "camera.fill")
                .font(.largeTitle)
            Text("Camera access is required to use LOCKED")
                .multilineTextAlignment(.center)
                .font(.headline)
            Text("Enable camera and photo library permissions in Settings to capture and save sessions.")
                .multilineTextAlignment(.center)
                .font(.subheadline)
                .foregroundColor(.secondary)

            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            } label: {
                HStack {
                    Image(systemName: "gearshape.fill")
                    Text("Open Settings")
                        .fontWeight(.semibold)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.orange.opacity(0.9))
                .foregroundColor(.black)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .padding(24)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .padding(24)
    }
}

private struct MiniHistogram: View {
    let bins: [Float]

    var body: some View {
        HStack(alignment: .bottom, spacing: 1) {
            ForEach(Array(bins.enumerated()), id: \.0) { _, value in
                RoundedRectangle(cornerRadius: 1)
                    .fill(Color.white.opacity(0.8))
                    .frame(width: 2, height: CGFloat(max(2, value * 30)))
            }
        }
    }
}

private struct CaptureButton: View {
    let action: () -> Void
    let enabled: Bool

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .strokeBorder(Color.white.opacity(0.9), lineWidth: 4)
                    .frame(width: 72, height: 72)
                Circle()
                    .fill(enabled ? Color.white.opacity(0.95) : Color.gray.opacity(0.4))
                    .frame(width: 58, height: 58)
            }
        }
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.6)
    }
}

private func shutterLabel(_ seconds: Double) -> String {
    if seconds >= 1 {
        return String(format: "%.0fs", seconds)
    }
    let denominator = Int(round(1.0 / seconds))
    return "1/\(denominator)s"
}

#Preview {
    ContentView()
}
