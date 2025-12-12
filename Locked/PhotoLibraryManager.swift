//
//  PhotoLibraryManager.swift
//  Locked
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import Foundation
import Photos

final class PhotoLibraryManager {
    func requestPermissionIfNeeded() async -> Bool {
        let status = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        if status == .authorized || status == .limited { return true }
        let granted = await PHPhotoLibrary.requestAuthorization(for: .addOnly) == .authorized
        return granted
    }

    func save(data: Data) async throws {
        let authorized = await requestPermissionIfNeeded()
        guard authorized else { throw SaveError.permissionDenied }

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            PHPhotoLibrary.shared().performChanges({
                let request = PHAssetCreationRequest.forAsset()
                request.addResource(with: .photo, data: data, options: nil)
            }, completionHandler: { success, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if success {
                    continuation.resume(returning: ())
                } else {
                    continuation.resume(throwing: SaveError.unknown)
                }
            })
        }
    }

    enum SaveError: Error {
        case permissionDenied
        case unknown
    }
}
