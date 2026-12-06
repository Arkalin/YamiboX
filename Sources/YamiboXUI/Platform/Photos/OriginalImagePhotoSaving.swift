import Foundation
import YamiboXCore

#if os(iOS)
@MainActor
enum OriginalImagePhotoSaving {
    static func save(_ source: YamiboImageSource, using loader: YamiboAttachmentOriginalImageLoader) async throws {
        let original = try await loader.originalImage(for: source)
        try Task.checkCancellation()
        let saver = ImagePhotoSaver()
        try await saver.saveImageData(original.data, mode: .original(filename: original.fileName))
    }

    static func failureMessage(for error: any Error, fallback: String) -> String {
        (LoadDiagnosticError.classificationError(error) as? YamiboAttachmentDownloadError)?.errorDescription ?? fallback
    }
}
#endif
