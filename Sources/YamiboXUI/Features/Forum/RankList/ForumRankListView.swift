import SwiftUI
import YamiboXCore

struct ForumRankListView: View {
    @Environment(\.forumTheme) private var theme
    @Environment(\.forumBlacklist) private var blacklist
    @State private var model: ForumRankListViewModel
    @State private var scrollPosition = ScrollPosition(edge: .top)
    let onThreadTap: (ForumThreadSummary) -> Void
    let onThreadReaderOverrideTap: ((ForumThreadSummary, YamiboThreadReaderOverride) -> Void)?
    let onEntryTap: (ForumRankListEntry) -> Void
    let onAuthorTap: (String, String?) -> Void

    init(
        model: ForumRankListViewModel,
        onThreadTap: @escaping (ForumThreadSummary) -> Void,
        onThreadReaderOverrideTap: ((ForumThreadSummary, YamiboThreadReaderOverride) -> Void)?,
        onEntryTap: @escaping (ForumRankListEntry) -> Void,
        onAuthorTap: @escaping (String, String?) -> Void
    ) {
        _model = State(wrappedValue: model)
        self.onThreadTap = onThreadTap
        self.onThreadReaderOverrideTap = onThreadReaderOverrideTap
        self.onEntryTap = onEntryTap
        self.onAuthorTap = onAuthorTap
    }

    var body: some View {
        ForumKeyboardBrowser(threadIDs: visibleThreads.map(\.tid), onOpen: { id in
            if let thread = visibleThreads.first(where: { $0.tid == id }) { onThreadTap(thread) }
        }) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    if let page = model.page {
                        optionRow(page.typeOptions)
                        optionRow(page.viewOptions)
                        optionRow(page.filterOptions)
                    }
                    content
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .scrollPosition($scrollPosition)
            .refreshableWithTopIndicator(isRefreshing: model.isLoading && model.page != nil) {
                await model.refresh()
            }
            .onChange(of: model.target) { _, _ in scrollPosition.scrollTo(edge: .top) }
            .onChange(of: model.page?.target) { _, _ in scrollPosition.scrollTo(edge: .top) }
        }
        .forumPageBackground()
        .tint(theme.accentText)
        .navigationTitle(L10n.string("forum.ranklist.title"))
        .yamiboInlineNavigationTitleDisplayMode()
        .task { await model.load() }
        .onDisappear { model.cancel() }
    }

    @ViewBuilder
    private func optionRow(_ options: [ForumRankListOption]) -> some View {
        if !options.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(options) { option in
                        Button {
                            Task { await model.select(option) }
                        } label: {
                            Text(option.title)
                                .font(.subheadline.weight(option.isSelected ? .semibold : .regular))
                                .foregroundStyle(option.isSelected ? theme.accentText : theme.secondaryText)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .forumCardBackground(cornerRadius: 14)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(option.isSelected ? .isSelected : [])
                    }
                }
            }
            .disabled(model.isLoading)
        }
    }

    @ViewBuilder
    private var content: some View {
        if model.isLoading && model.page == nil {
            ContentLoadingView(text: L10n.string("common.loading"))
        } else if let error = model.errorMessage, model.page == nil {
            failure(error)
        } else if let page = model.page {
            if let error = model.errorMessage { failure(error) }
            if page.entries.isEmpty {
                ContentUnavailableView(L10n.string("forum.ranklist.empty"), systemImage: "trophy")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
            } else if visibleEntries.isEmpty {
                ForumBlacklistEmptyView()
            }
            ForEach(visibleEntries) { entry in
                entryRow(entry, page: page)
            }
            if let notice = page.notice {
                Text(notice)
                    .font(.footnote)
                    .foregroundStyle(theme.tertiaryText)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .multilineTextAlignment(.center)
            }
        }
    }

    @ViewBuilder
    private func entryRow(_ entry: ForumRankListEntry, page: ForumRankListPage) -> some View {
        if let thread = entry.threadSummary(in: page) {
            ForumThreadSummaryRowView(
                thread: thread,
                onThreadTap: { onThreadTap(thread) },
                onAuthorTap: onAuthorTap,
                onReaderOverrideTap: readerOverrideHandler(for: thread),
                rank: entry.rank,
                showsAuthorAvatar: entry.avatarURL != nil,
                extraMetric: entry.extraMetric(in: page)
            )
        } else {
            ForumRankListSubjectRow(entry: entry, onTap: { onEntryTap(entry) })
        }
    }

    private func readerOverrideHandler(for thread: ForumThreadSummary) -> ((YamiboThreadReaderOverride) -> Void)? {
        guard let handler = onThreadReaderOverrideTap else { return nil }
        return { handler(thread, $0) }
    }

    private var visibleEntries: [ForumRankListEntry] {
        (model.page?.entries ?? []).filter { entry in
            if case let .member(uid) = entry.subject, blacklist?.contains(uid) == true { return false }
            return blacklist?.contains(entry.authorID) != true
        }
    }

    private var visibleThreads: [ForumThreadSummary] {
        guard let page = model.page else { return [] }
        return visibleEntries.compactMap { $0.threadSummary(in: page) }
    }

    private func failure(_ message: String) -> some View {
        LoadFailureView(message: message, details: model.errorDetails) { Task { await model.retry() } }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
    }
}

private extension ForumRankListEntry {
    func threadSummary(in page: ForumRankListPage) -> ForumThreadSummary? {
        guard case let .thread(tid) = subject else { return nil }
        let view = Self.selectedView(in: page)
        let replyCount = view == "replies" ? metric?.value : nil
        let viewCount = view == "views" ? metric?.value : nil
        var summaryParts = Array(details.dropLast())
        if let metric, !Self.footerViews.contains(view) {
            summaryParts.append(metric.label.isEmpty ? "\(metric.value)" : "\(metric.label) \(metric.value)")
        }
        let summary = summaryParts.joined(separator: " · ")
        return ForumThreadSummary(
            tid: tid,
            title: title,
            url: YamiboRoute.threadByID(tid: tid, page: 1, authorID: nil, reverse: false).url,
            fid: boardID,
            authorName: authorName,
            authorID: authorID,
            authorAvatarURL: avatarURL,
            description: summary.isEmpty ? nil : summary,
            tag: boardName,
            isPoll: page.target.type == .poll,
            replyCount: replyCount,
            viewCount: viewCount,
            lastActivityText: details.last
        )
    }

    func extraMetric(in page: ForumRankListPage) -> ForumThreadSummaryMetric? {
        guard case .thread = subject, let metric else { return nil }
        let systemImage: String
        switch Self.selectedView(in: page) {
        case "heats": systemImage = "flame"
        case "favtimes": systemImage = "star"
        case "sharetimes": systemImage = "square.and.arrow.up"
        default: return nil
        }
        return ForumThreadSummaryMetric(
            systemImage: systemImage,
            value: metric.value,
            accessibilityLabel: metric.label.isEmpty ? "\(metric.value)" : "\(metric.label) \(metric.value)"
        )
    }

    private static let footerViews: Set<String> = ["replies", "views", "heats", "favtimes", "sharetimes"]

    private static func selectedView(in page: ForumRankListPage) -> String {
        page.viewOptions.first(where: \.isSelected)?.target.view ?? page.target.view ?? ""
    }
}

private struct ForumRankListSubjectRow: View {
    @Environment(\.forumTheme) private var theme
    let entry: ForumRankListEntry
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .center, spacing: 10) {
                ForumRankBadge(rank: entry.rank)
                if case .member = entry.subject {
                    ForumAvatarView(url: entry.avatarURL, size: 36)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(entry.title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(theme.primaryText)
                        .multilineTextAlignment(.leading)
                    if !subtitleParts.isEmpty {
                        Text(subtitleParts.joined(separator: " · "))
                            .font(.caption)
                            .foregroundStyle(theme.secondaryText)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(13)
            .forumCardBackground()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var subtitleParts: [String] {
        guard let metric = entry.metric else { return entry.details }
        let metricText = metric.label.isEmpty ? "\(metric.value)" : "\(metric.label) \(metric.value)"
        return [metricText] + entry.details
    }
}
