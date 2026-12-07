import SwiftUI
import YamiboXCore

public struct ForumNavigationHostView: View {
    @State private var model: ForumHomeViewModel
    @State private var navigator: ForumDestinationNavigator
    @State private var handoffNavigationRevision: UUID?

    private let appModel: YamiboAppModel
    private let theme: ForumTheme

    public init(
        dependencies: ForumNavigationDependencies,
        appModel: YamiboAppModel,
        theme: ForumTheme = .classic
    ) {
        self.appModel = appModel
        self.theme = theme
        _model = State(wrappedValue: ForumHomeViewModel(dependencies: dependencies.forum))
        _navigator = State(wrappedValue: ForumDestinationNavigator(
            dependencies: dependencies,
            actions: appModel.forumNavigationActions,
            mode: .forumTab,
            usesSplitNavigation: UIDevice.current.userInterfaceIdiom == .pad
        ))
    }

    public var body: some View {
        ForumBrowserNavigationView(navigator: navigator, appModel: appModel) {
            ForumHomeView(
                model: model,
                onBoardTap: { navigator.openBoard($0, fromBrowserList: true) },
                onCarouselTap: { navigator.openCarouselItem($0, fromBrowserList: true) }
            )
            .navigationTitle(L10n.string("forum.default_title"))
            .yamiboInlineNavigationTitleDisplayMode()
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        navigator.openSearch(fid: nil, fromBrowserList: true)
                    } label: {
                        Image(systemName: "magnifyingglass")
                    }
                    .accessibilityLabel(L10n.string("forum.home.search_placeholder"))
                    .keyboardShortcut("f", modifiers: .command)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        navigator.route(ForumRankListLastTarget.current().url, source: .external, fromBrowserList: true)
                    } label: {
                        Image(systemName: "trophy")
                    }
                    .accessibilityLabel(L10n.string("forum.ranklist.title"))
                }
            }
            .forumNavigationBarStyle()
        }
        .id(handoffNavigationRevision)
        .task {
            await model.load()
        }
        .onChange(of: appModel.forumNavigationRequest?.id, initial: true) { _, _ in
            guard let request = appModel.claimForumNavigationRequest() else { return }
            if let context = request.handoffThread {
                navigator.cancelContentOpen()
                navigator.path = [.threadReader(context)]
                handoffNavigationRevision = request.id
            } else if let destination = request.contentDestination {
                navigator.openContent(request.url, destination: destination)
            } else {
                navigator.route(request.url, source: request.source, title: request.title)
            }
        }
        .onChange(of: appModel.forumSearchRequest?.id, initial: true) { _, _ in
            guard appModel.claimForumSearchRequest() != nil else { return }
            navigator.openSearch(fid: nil, fromBrowserList: true)
        }
        .forumTheme(theme)
        .readerTransitionOverlay(
            isPresented: navigator.isOpeningContent,
            title: L10n.string("common.loading"),
            onCancel: navigator.cancelContentOpen
        )
        .onChange(of: appModel.selectedTab) { _, tab in
            if tab != .forum { navigator.cancelContentOpen() }
        }
    }
}
