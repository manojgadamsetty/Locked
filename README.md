# LOCKED - Professional iOS Camera Application

A production-grade camera application for iOS 17+ that combines manual camera control with on-device machine learning to ensure consistent, high-quality photo captures.

## Overview

LOCKED is designed for photographers and content creators who need precise control over their camera settings combined with intelligent guidance to avoid common capture failures like motion blur and exposure inconsistency. The app implements session-based locking to maintain consistent parameters across multiple shots while providing real-time risk assessment.

## Key Features

### Core Camera Control
- Manual ISO adjustment with device-specific limits
- Shutter speed control for motion blur prevention
- White balance locking with Kelvin temperature adjustment
- Exposure bias (EV) compensation
- Focus locking for precise focus management
- Session locking to maintain consistent settings across captures

### Intelligent Risk Assessment
- Real-time motion blur detection using frame motion analysis
- Consistency prediction via histogram divergence tracking
- Live feature extraction (luminance histogram, frame delta)
- Visual risk warnings with severity levels
- Haptic feedback on lock transitions and captures

### User Interface
- Minimal camera preview overlay with essential controls
- iOS Camera app-inspired design language
- Dedicated controls sheet with iOS Settings-style layout
- Real-time histogram visualization
- Permission handling with Settings deep link

### Technical Foundation
- AVFoundation for camera control and capture
- SwiftUI for user interface
- Core ML-ready architecture for future model integration
- On-device processing (no cloud dependencies)
- PHPhotoLibrary integration for photo saves (add-only permissions)

## Architecture

### System Architecture Diagram

```mermaid
graph TD
    A["SwiftUI Layer"] --> B["ContentView<br/>(Camera UI)"]
    A --> C["ControlsView<br/>(Settings Sheet)"]
    A --> D["CameraPreviewView<br/>(Video Preview)"]
    
    B --> E["CameraViewModel<br/>(MVVM State Manager)"]
    C --> E
    D --> E
    
    E --> F["CameraSessionManager"]
    E --> G["FeatureExtractor"]
    E --> H["MLInferenceEngine"]
    
    F --> I["AVFoundation<br/>Camera System"]
    G --> I
    
    F -.->|applies settings| I
    G -.->|processes frames| I
    H -.->|risk scoring| G
```

### Data Flow Diagram

```mermaid
graph LR
    A["Video Input Stream<br/>60 FPS"] --> B["AVCaptureVideoDataOutput<br/>Sample Buffer"]
    B --> C["FeatureExtractor<br/>Real-time Analysis"]
    C --> D["Histogram<br/>32-bin Distribution"]
    C --> E["Luminance Mean<br/>+ Frame Delta"]
    D --> F["MLInferenceEngine<br/>Risk Assessment"]
    E --> F
    F --> G["Consistency<br/>Risk Score"]
    F --> H["Motion Blur<br/>Risk Score"]
    G --> I["CameraViewModel<br/>Generate Warnings"]
    H --> I
    I --> J["Update UI<br/>Warnings & Histogram"]
```

### Project Structure
```
Locked/
├── CameraModels.swift          # Domain models (settings, phases, limits)
├── CameraSessionManager.swift  # AVFoundation session management
├── CameraViewModel.swift       # Main state orchestration (MVVM)
├── CameraPreviewView.swift     # SwiftUI camera preview wrapper
├── FeatureExtractor.swift      # Real-time video frame analysis
├── MLInferenceEngine.swift     # Risk prediction (heuristic + ML ready)
├── PhotoLibraryManager.swift   # Async photo saving
├── HapticsManager.swift        # Tactile feedback
├── ContentView.swift           # Main camera UI
├── ControlsView.swift          # Dedicated controls screen
├── LockedApp.swift             # App entry point
└── Assets.xcassets/            # App icons and colors
```

### UI Layout Diagram

```mermaid
graph TB
    subgraph ContentView["ContentView (Main Camera)"]
        Preview["CameraPreviewView<br/>Live Video Feed"]
        TopBar["Top Bar<br/>[⚙ Settings] [🔒 LOCKED] [Motion: 0.5]"]
        Warning["Risk Warning Banner<br/>High Risk: Motion blur detected"]
        BottomControls["Bottom Controls"]
        Histogram["Histogram<br/>32-bin Display"]
        CaptureBtn["Capture Button<br/>●"]
        LockBtn["Lock/Unlock<br/>Toggle"]
    end
    
    subgraph ControlsSheet["ControlsView (Settings Sheet)"]
        Status["Session Status<br/>LOCKED"]
        ISO["ISO Slider<br/>100 ---- 3200"]
        Shutter["Shutter Speed<br/>1/4000 ---- 1/3"]
        WB["White Balance<br/>2000K ---- 10000K"]
        EV["Exposure Bias<br/>-2.0 EV ---- +2.0 EV"]
        Focus["Focus Lock Toggle"]
        Warnings["Warnings List"]
        LockButton["Lock/Unlock Button"]
    end
    
    Preview -.->|Live Feed| ContentView
    TopBar -.->|UI Elements| ContentView
    Warning -.->|Risk Status| ContentView
    Histogram -.->|Feature Data| BottomControls
    CaptureBtn -.->|Photo Capture| BottomControls
    LockBtn -.->|Session Control| BottomControls
    
    CaptureBtn -->|Tap| ControlsSheet
```
   │  Session Status:                     │
   │  Status: LOCKED                      │
   │                                      │
   │  Manual Controls:                    │
   │  ISO:           [=========>] 400     │
   │  Shutter Speed: [=====>] 1/125       │
   │  White Balance: [=======>] 6500K     │
   │  Exposure Bias: [===] 0.0 EV         │
   │  Focus Lock:    [X] ON               │
   │                                      │
   │  Warnings:                           │
   │  - Low risk: Histogram consistent    │
   │  - Medium risk: Slight motion        │
   │                                      │
   │  [     Lock Session      ]           │
   │  [     Unlock Session    ]           │
   │                                      │
   └──────────────────────────────────────┘
```

### Camera Settings Control Flow

```mermaid
graph TD
    A["User Adjustment<br/>Slider Interaction"] --> B["ControlsView Slider<br/>Update @Published"]
    B --> C["CameraViewModel<br/>Update settings"]
    C --> D["CameraSessionManager<br/>Apply to AVDevice"]
    D --> E["AVCaptureDevice<br/>Lock & Configure"]
    E --> F["Live Preview Updated<br/>Reflected in Real-time"]
```

### Risk Assessment Decision Tree

```mermaid
graph TD
    A["Frame Captured"] --> B["Extract Features"]
    B --> C["Histogram<br/>32-bin Distribution"]
    B --> D["Luminance Mean<br/>& Frame Delta"]
    C --> E["Consistency<br/>Risk Assessment"]
    D --> E
    E --> F["Calculate KL-divergence<br/>Luminance Delta<br/>ISO Penalty"]
    C --> G["Motion Blur<br/>Risk Assessment"]
    D --> G
    G --> H["Calculate Shutter Risk<br/>Motion Delta<br/>Edge Variance"]
    F --> I{Risk Score}
    H --> J{Risk Score}
    I -->|< 0.3| K["GREEN<br/>Low Risk"]
    I -->|>= 0.3| L["YELLOW/RED<br/>Show Warning"]
    J -->|< 0.3| K
    J -->|>= 0.3| L
    K --> M["Update UI<br/>No Warning"]
    L --> N["Update UI<br/>Display Warning"]
```

### Histogram Analysis Diagram

```mermaid
graph LR
    A["16-bit Color Channel"] --> B["Luminance Conversion"]
    B --> C["0-255 Intensity Mapping"]
    C --> D["32-Bin Distribution"]
    D --> E["Bins 0-3<br/>Dark"]
    D --> F["Bins 4-7<br/>"]
    D --> G["Bins 8-11<br/>"]
    D --> H["Bins 12-15<br/>"]
    D --> I["Bins 16-19<br/>Mid"]
    D --> J["Bins 20-23<br/>"]
    D --> K["Bins 24-27<br/>"]
    D --> L["Bins 28-31<br/>Bright"]
    
    E --> M["Normalized Distribution<br/>0.0 - 1.0"]
    F --> M
    G --> M
    H --> M
    I --> M
    J --> M
    K --> M
    L --> M
    
    M --> N["Use Cases"]
    N --> N1["Consistency Check<br/>Compare baseline"]
    N --> N2["Motion Detection<br/>Rapid bin changes"]
    N --> N3["Exposure Analysis<br/>Clipping detection"]
```

### Design Patterns
- MVVM with SwiftUI ObservableObject
- Async/await for asynchronous operations
- CheckedContinuation for bridging AVFoundation delegates
- Delegation pattern for sample buffer processing
- Separation of concerns (UI, state, camera, ML)

## Camera Control Details

### Manual Controls
The app provides full manual control over:
- **ISO**: Device-specific range (typically 100-3200 on modern iPhones)
- **Shutter Speed**: Duration-based control (1/4000s to 1/3s range)
- **White Balance**: 2000K to 10000K Kelvin temperature adjustment
- **Exposure Bias**: -2.0 to +2.0 EV (device-dependent)
- **Focus**: Lock/unlock with continuous autofocus fallback

### Session Locking
When a session is locked:
1. All manual settings are frozen
2. Feature extractor and ML models reset to establish new baseline
3. Haptic feedback confirms lock activation
4. Risk warnings update based on locked settings
5. Photographer can capture multiple frames with identical settings

## Risk Assessment System

### Consistency Prediction
Monitors histogram divergence from session baseline using:
- KL-divergence metric on 32-bin luminance histogram
- Luminance mean frame-to-frame delta
- ISO-based noise penalty

### Motion Blur Detection
Evaluates motion blur risk via:
- Shutter speed analysis (slower = higher risk)
- Frame motion delta tracking
- Edge variance measurement from histogram

Both models use heuristic algorithms ready for Core ML model swap.

## Permissions

The app requires:
- **Camera Permission**: Required for live preview and capture
- **Photo Library Add-Only**: Required to save captures (no album creation)

Permissions are requested at first launch with clear explanations and Settings deep link for revocation.

## Building & Running

### Requirements
- Xcode 15.2+
- iOS 17.0+
- Swift 5.0+
- iPhone (iPad support in future versions)

### Build Steps
1. Open Locked.xcodeproj in Xcode
2. Select target device or simulator
3. Build (Cmd+B)
4. Run (Cmd+R)

### First Run
- Grant camera permission when prompted
- Grant photo library add-only permission when prompted
- Configure manual controls in the dedicated controls sheet
- Tap lock button to establish session baseline
- Start capturing

## Performance Considerations

### Frame Processing
- 32-bin histogram computation: O(n) where n = frame pixels
- Sample buffer processing on dedicated serial queue
- Memory-efficient buffer analysis with early exit on nil checks

### Preview Performance
- 60 FPS target on supported devices
- Adaptive frame rate handling
- Thermal management via sessionQueue prioritization

### ML Integration
- All inference happens on-device
- No network connectivity required
- Models run on CPU/Neural Engine (device-dependent)

## Future Enhancements

### Core ML Models
- Replace heuristic consistency predictor with trained model
- Implement motion blur classifier
- Add exposure quality assessment

### UI Improvements
- Preset configurations (portrait, landscape, macro, video)
- Filter library (black & white, vintage, etc.)
- Advanced histogram analysis (RGB channels)
- Focus peaking visualization

### Capture Pipeline
- Burst mode with settings consistency
- RAW capture support
- Metadata preservation (EXIF)
- Smart exposure bracketing

## Troubleshooting

### FigCapture Errors
If you see "err=-12710" or "err=-17281" errors:
1. Clean build (Cmd+Shift+K)
2. Restart simulator or device
3. Reset camera permissions in Settings
4. Ensure sufficient system resources

### Permission Issues
If permissions aren't being requested:
1. Reset simulator (Erase All Content and Settings)
2. Verify INFOPLIST_KEY_ build settings are configured
3. Check app sandbox permissions in project settings

### Preview Not Showing
1. Ensure camera is available on device
2. Verify session queue operations are not blocked
3. Check AVCaptureSession logging output

## Code Attribution

Created by Manoj Gadamsetty on 04/01/26.

## License

Proprietary - All rights reserved.

---

For questions or feature requests, refer to the inline code documentation in each Swift file.
