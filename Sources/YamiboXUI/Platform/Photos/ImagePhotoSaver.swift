import Foundation

#if os(iOS)
import Photos
import UIKit

enum ImagePhotoSaveError: Error, Equatable {
    case authorizationDenied
}

protocol ImagePhotoLibraryWriting {
    func authorizationStatus(for accessLevel: PHAccessLevel) -> PHAuthorizationStatus
    func requestAuthorization(for accessLevel: PHAccessLevel) async -> PHAuthorizationStatus
    func performChanges(_ changes: @escaping () -> Void) async throws
}

struct ImagePhotoSaver {
    private let photoLibrary: any ImagePhotoLibraryWriting

    init(photoLibrary: any ImagePhotoLibraryWriting = SystemImagePhotoLibraryWriter()) {
        self.photoLibrary = photoLibrary
    }

    enum SaveMode {
        case standard
        case original(filename: String?)
    }

    func saveImageData(_ data: Data, mode: SaveMode = .standard) async throws {
        try await authorizeIfNeeded()
        try Task.checkCancellation()
        do {
            try await photoLibrary.performChanges {
                let request = PHAssetCreationRequest.forAsset()
                let options: PHAssetResourceCreationOptions?
                if case let .original(filename) = mode, let filename, !filename.isEmpty {
                    let resourceOptions = PHAssetResourceCreationOptions()
                    resourceOptions.originalFilename = filename
                    options = resourceOptions
                } else {
                    options = nil
                }
                request.addResource(with: .photo, data: data, options: options)
            }
        } catch {
            guard case .standard = mode, let image = UIImage(data: data) else {
                throw error
            }
            try await photoLibrary.performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }
        }
    }

    private func authorizeIfNeeded() async throws {
        switch photoLibrary.authorizationStatus(for: .addOnly) {
        case .authorized, .limited:
            return
        case .notDetermined:
            let status = await photoLibrary.requestAuthorization(for: .addOnly)
            guard status == .authorized || status == .limited else {
                throw ImagePhotoSaveError.authorizationDenied
            }
        case .denied, .restricted:
            throw ImagePhotoSaveError.authorizationDenied
        @unknown default:
            throw ImagePhotoSaveError.authorizationDenied
        }
    }
}

struct SystemImagePhotoLibraryWriter: ImagePhotoLibraryWriting {
    func authorizationStatus(for accessLevel: PHAccessLevel) -> PHAuthorizationStatus {
        PHPhotoLibrary.authorizationStatus(for: accessLevel)
    }

    func requestAuthorization(for accessLevel: PHAccessLevel) async -> PHAuthorizationStatus {
        await withCheckedContinuation { (continuation: CheckedContinuation<PHAuthorizationStatus, Never>) in
            PHPhotoLibrary.requestAuthorization(for: accessLevel) { status in
                continuation.resume(returning: status)
            }
        }
    }

    func performChanges(_ changes: @escaping () -> Void) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            PHPhotoLibrary.shared().performChanges(changes) { success, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if success {
                    continuation.resume()
                } else {
                    continuation.resume(throwing: CocoaError(.userCancelled))
                }
            }
        }
    }
}
#endif
