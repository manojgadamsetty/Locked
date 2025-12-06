//
//  ControlsView.swift
//  Locked
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import SwiftUI

struct ControlsView: View {
    @ObservedObject var viewModel: CameraViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    sessionInfo
                    
                    Divider()
                    
                    manualControls
                    
                    Divider()
                    
                    lockControls
                }
                .padding()
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Camera Controls")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var sessionInfo: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Session Status")
                    .font(.headline)
                Spacer()
                HStack(spacing: 6) {
                    Circle()
                        .fill(viewModel.isLocked ? Color.green : Color.orange)
                        .frame(width: 10, height: 10)
                    Text(viewModel.lockLabel)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(viewModel.isLocked ? .green : .orange)
                }
            }
            
            if viewModel.isLocked {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Locked Settings")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 16) {
                        infoTag(label: "ISO", value: "\(Int(viewModel.settings.iso))")
                        infoTag(label: "Shutter", value: shutterLabel(viewModel.settings.shutterSpeed))
                        infoTag(label: "WB", value: "\(Int(viewModel.settings.whiteBalanceKelvin))K")
                        infoTag(label: "EV", value: String(format: "%+.1f", viewModel.settings.exposureBias))
                    }
                }
                .padding(12)
                .background(Color.green.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
    }
    
    private var manualControls: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Manual Controls")
                .font(.headline)
            
            sliderControl(
                title: "ISO",
                value: Binding(
                    get: { Double(viewModel.settings.iso) },
                    set: { viewModel.updateISO(Float($0)) }
                ),
                range: Double(viewModel.limits.isoRange.lowerBound)...Double(viewModel.limits.isoRange.upperBound),
                display: "\(Int(viewModel.settings.iso))",
                icon: "camera.aperture"
            )
            
            sliderControl(
                title: "Shutter Speed",
                value: Binding(
                    get: { viewModel.settings.shutterSpeed },
                    set: { viewModel.updateShutter($0) }
                ),
                range: viewModel.limits.shutterRange,
                display: shutterLabel(viewModel.settings.shutterSpeed),
                icon: "timer"
            )
            
            sliderControl(
                title: "White Balance",
                value: Binding(
                    get: { Double(viewModel.settings.whiteBalanceKelvin) },
                    set: { viewModel.updateWhiteBalance(Float($0)) }
                ),
                range: Double(viewModel.limits.whiteBalanceRange.lowerBound)...Double(viewModel.limits.whiteBalanceRange.upperBound),
                display: "\(Int(viewModel.settings.whiteBalanceKelvin))K",
                icon: "thermometer"
            )
            
            sliderControl(
                title: "Exposure Bias",
                value: Binding(
                    get: { Double(viewModel.settings.exposureBias) },
                    set: { viewModel.updateExposureBias(Float($0)) }
                ),
                range: Double(viewModel.limits.exposureBiasRange.lowerBound)...Double(viewModel.limits.exposureBiasRange.upperBound),
                display: String(format: "%+.1f EV", viewModel.settings.exposureBias),
                icon: "sun.max"
            )
            
            Toggle(isOn: Binding(
                get: { viewModel.settings.isFocusLocked },
                set: { viewModel.toggleFocusLock($0) }
            )) {
                HStack {
                    Image(systemName: "viewfinder.circle")
                    Text("Lock Focus")
                        .font(.subheadline.weight(.medium))
                }
            }
            .toggleStyle(SwitchToggleStyle(tint: .orange))
        }
        .disabled(viewModel.isLocked)
        .opacity(viewModel.isLocked ? 0.5 : 1)
    }
    
    private var lockControls: some View {
        VStack(spacing: 12) {
            if !viewModel.warnings.isEmpty {
                VStack(spacing: 8) {
                    ForEach(viewModel.warnings) { warning in
                        HStack(spacing: 10) {
                            Image(systemName: warning.level == .warning ? "exclamationmark.triangle.fill" : "exclamationmark.circle")
                                .foregroundColor(warning.level == .warning ? .yellow : .orange)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(warning.message)
                                    .font(.caption.weight(.semibold))
                                Text(warning.advice)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                        }
                        .padding(10)
                        .background(Color.orange.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                }
            }
            
            Button(action: viewModel.toggleLock) {
                HStack {
                    Image(systemName: viewModel.isLocked ? "lock.fill" : "lock.open")
                    Text(viewModel.isLocked ? "Unlock Session" : "Lock Session")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.isLocked ? Color.green : Color.orange)
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }
    
    private func sliderControl(title: String, value: Binding<Double>, range: ClosedRange<Double>, display: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.orange)
                Text(title)
                    .font(.subheadline.weight(.medium))
                Spacer()
                Text(display)
                    .font(.subheadline.monospacedDigit())
                    .foregroundColor(.secondary)
            }
            Slider(value: value, in: range)
                .tint(.orange)
        }
    }
    
    private func infoTag(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
            Text(value)
                .font(.caption.weight(.semibold))
        }
    }
    
    private func shutterLabel(_ seconds: Double) -> String {
        if seconds >= 1 {
            return String(format: "%.0fs", seconds)
        }
        let denominator = Int(round(1.0 / seconds))
        return "1/\(denominator)s"
    }
}
