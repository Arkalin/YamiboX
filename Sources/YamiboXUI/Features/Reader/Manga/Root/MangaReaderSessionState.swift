import Observation
import YamiboXCore

enum MangaReaderPanel: ReaderPanelRoute, Hashable {
    case settings
    case download
    case companion(MangaReaderCompanion)

    var id: Self { self }

    var isCompanionPanel: Bool {
        if case .companion = self { return true }
        return false
    }
}

@MainActor
@Observable
final class MangaReaderSessionState {
    let model: MangaReaderViewModel
    let viewportHandoff = MangaViewportHandoff()
    let pagedZoom = MangaPagedZoomSession()
    var isDismissing = false
    var isChromeVisible = true
    var presentedPanel: MangaReaderPanel?
    var forumThreadOverlayItem: ForumThreadOverlayItem?
    var rememberedAnnotationSegment: ReaderAnnotationSegment?
    var readerLibraryTab: ReaderLibraryPanelTab = .bookmarks
    var likedItemForActionTarget: LikeItem?
    var noteEditTarget: LikeItem?
    var imageSavePresentation = MangaImageSavePresentationState()
    var isPhotoPermissionAlertPresented = false
    var canRestoreMangaCover = false
    var isSavingImage = false
    var isDownloadingOriginalImage = false

    @ObservationIgnored private var preparation: Task<Void, Never>?

    init(model: MangaReaderViewModel) {
        self.model = model
    }

    deinit { preparation?.cancel() }

    func prepareIfNeeded() {
        guard preparation == nil else { return }
        preparation = Task { [model] in
            await model.prepare()
        }
    }

    func end() {
        preparation?.cancel()
        preparation = nil
    }
}
