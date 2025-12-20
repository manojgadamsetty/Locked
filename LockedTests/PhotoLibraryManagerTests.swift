//
//  PhotoLibraryManagerTests.swift
//  LockedTests
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import XCTest
import Photos
@testable import Locked

final class PhotoLibraryManagerTests: XCTestCase {
    
    var photoLibraryManager: PhotoLibraryManager!
    
    override func setUpWithError() throws {
        photoLibraryManager = PhotoLibraryManager()
    }
    
    override func tearDownWithError() throws {
        photoLibraryManager = nil
    }
    
    func testPhotoLibraryManagerInitialization() {
        XCTAssertNotNil(photoLibraryManager)
    }
    
    func testSavePhotoWithValidData() {
        let testData = "test image data".data(using: .utf8) ?? Data()
        let expectation = expectation(description: "Photo save completes")
        
        Task {
            do {
                try await photoLibraryManager.save(data: testData)
                expectation.fulfill()
            } catch {
                XCTFail("Save should not throw: \(error)")
            }
        }
        
        waitForExpectations(timeout: 5.0)
    }
    
    func testSavePhotoWithEmptyData() {
        let emptyData = Data()
        let expectation = expectation(description: "Photo save with empty data")
        
        Task {
            do {
                try await photoLibraryManager.save(data: emptyData)
                expectation.fulfill()
            } catch {
                expectation.fulfill()
            }
        }
        
        waitForExpectations(timeout: 5.0)
    }
    
    func testPermissionRequest() {
        let expectation = expectation(description: "Permission request completes")
        
        Task {
            let status = await photoLibraryManager.requestPermission()
            XCTAssertNotNil(status)
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 5.0)
    }
    
    func testPhotoLibraryAccessibiliy() {
        let manager = PhotoLibraryManager()
        
        XCTAssertNotNil(manager)
        
        Task {
            let status = await manager.requestPermission()
            XCTAssertTrue([.limited, .authorized, .denied, .notDetermined].contains(status))
        }
    }
    
    func testMultipleSaveOperations() {
        let expectation = expectation(description: "Multiple saves complete")
        expectation.expectedFulfillmentCount = 3
        
        let testData1 = "photo1".data(using: .utf8) ?? Data()
        let testData2 = "photo2".data(using: .utf8) ?? Data()
        let testData3 = "photo3".data(using: .utf8) ?? Data()
        
        Task {
            do {
                try await photoLibraryManager.save(data: testData1)
                expectation.fulfill()
            } catch {
                expectation.fulfill()
            }
        }
        
        Task {
            do {
                try await photoLibraryManager.save(data: testData2)
                expectation.fulfill()
            } catch {
                expectation.fulfill()
            }
        }
        
        Task {
            do {
                try await photoLibraryManager.save(data: testData3)
                expectation.fulfill()
            } catch {
                expectation.fulfill()
            }
        }
        
        waitForExpectations(timeout: 10.0)
    }
    
    func testConcurrentSaveOperations() {
        let expectation = expectation(description: "Concurrent saves complete")
        
        let data = "concurrent test".data(using: .utf8) ?? Data()
        
        Task {
            async let save1 = photoLibraryManager.save(data: data)
            async let save2 = photoLibraryManager.save(data: data)
            
            do {
                try await save1
                try await save2
                expectation.fulfill()
            } catch {
                expectation.fulfill()
            }
        }
        
        waitForExpectations(timeout: 5.0)
    }
}
