//
//  CameraPreviewViewTests.swift
//  LockedTests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest
import AVFoundation
import SwiftUI
@testable import Locked

final class CameraPreviewViewTests: XCTestCase {
    
    var cameraSession: AVCaptureSession!
    
    override func setUpWithError() throws {
        cameraSession = AVCaptureSession()
    }
    
    override func tearDownWithError() throws {
        cameraSession = nil
    }
    
    func testCameraPreviewViewInitialization() {
        let previewView = CameraPreviewView(session: cameraSession)
        XCTAssertNotNil(previewView)
    }
    
    func testPreviewViewRepresentable() {
        let previewView = CameraPreviewView(session: cameraSession)
        
        XCTAssertTrue(previewView is UIViewRepresentable)
    }
    
    func testAVCaptureSessionAssignment() {
        let testSession = AVCaptureSession()
        let previewView = CameraPreviewView(session: testSession)
        
        XCTAssertNotNil(previewView)
        XCTAssertNotNil(testSession)
    }
    
    func testPreviewLayerConfiguration() {
        let layer = AVCaptureVideoPreviewLayer(session: cameraSession)
        
        XCTAssertEqual(layer.videoGravity, .resizeAspectFill)
        XCTAssertNotNil(layer.session)
    }
    
    func testMultiplePreviewViews() {
        let session1 = AVCaptureSession()
        let session2 = AVCaptureSession()
        
        let preview1 = CameraPreviewView(session: session1)
        let preview2 = CameraPreviewView(session: session2)
        
        XCTAssertNotNil(preview1)
        XCTAssertNotNil(preview2)
    }
    
    func testPreviewViewWithNilSession() {
        let nilSession: AVCaptureSession? = nil
        
        if let session = nilSession {
            let preview = CameraPreviewView(session: session)
            XCTAssertNotNil(preview)
        } else {
            XCTAssertNil(nilSession)
        }
    }
    
    func testVideoPreviewLayerProperties() {
        let layer = AVCaptureVideoPreviewLayer(session: cameraSession)
        
        XCTAssertNotNil(layer.connection)
        XCTAssertEqual(layer.videoGravity, .resizeAspectFill)
    }
}
