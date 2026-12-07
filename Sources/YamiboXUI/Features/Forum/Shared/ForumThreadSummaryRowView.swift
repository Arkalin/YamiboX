import SwiftUI
import YamiboXCore

struct ForumThreadSummaryRowView: View {
    @Environment(\.forumTheme) private var theme
    @Environment(\.selectedForumThreadID) private var selectedThreadID
    @Environment(\.keyboardFocusedForumThreadID) private var keyboardFocusedThreadID
    let thread: ForumThreadSummary
    let onThreadTap: () -> Void
    let onAuthorTap: (String, String?) -> Void
    var onReaderOverrideTap: ((YamiboThreadReaderOverride) -> Void)?
    var rank: Int?
    var showsAuthorAvatar = true
    var extraMetric: ForumThreadSummaryMetric?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                if let rank {
                    ForumRankBadge(rank: rank)
                }
                ForumThreadSummaryMetaView(
                    authorName: thread.authorName,
                    authorID: thread.authorID,
                    authorAvatarURL: thread.authorAvatarURL,
                    showsAuthorAvatar: showsAuthorAvatar,
                    lastActivityText: thread.lastActivityText,
                    onAuthorTap: onAuthorTap
                )
            }

            Button(action: onThreadTap) {
                VStack(alignment: .leading, spacing: 10) {
                    ForumThreadSummaryTitleView(title: thread.title, isPoll: thread.isPoll)

                    if let description = thread.description {
                        Text(description)
                            .font(.subheadline)
                            .foregroundStyle(theme.decoration.opacity(0.65))
                            .lineLimit(3)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    ForumThreadSummaryFooterView(
                        tag: thread.tag,
                        viewCount: thread.viewCount,
                        replyCount: thread.replyCount,
                        extraMetric: extraMetric
                    )
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(13)
        .forumCardBackground()
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .fill(keyboardFocusedThreadID == thread.tid ? theme.accentText.opacity(0.14) : .clear)
                .allowsHitTesting(false)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(theme.accentText, lineWidth: selectedThreadID == thread.tid ? 2 : 0)
                .allowsHitTesting(false)
        }
        .accessibilityAddTraits(selectedThreadID == thread.tid ? .isSelected : [])
        .forumThreadReaderOverrideContextMenu(onSelect: onReaderOverrideTap)
        .accessibilityIdentifier("forum-thread-row-\(thread.tid)")
        .id(thread.tid)
    }
}

struct ForumThreadSummaryMetric {
    let systemImage: String
    let value: Int
    let accessibilityLabel: String
}

struct ForumRankBadge: View {
    @Environment(\.forumTheme) private var theme
    let rank: Int

    var body: some View {
        Text(verbatim: "\(rank)")
            .font(.caption.monospacedDigit().weight(.bold))
            .foregroundStyle(rank <= 3 ? Color.white : theme.secondaryText)
            .frame(minWidth: 26, minHeight: 26)
            .padding(.horizontal, rank >= 100 ? 4 : 0)
            .background(rank <= 3 ? theme.prominentSurface : theme.selectedFill, in: Capsule())
            .accessibilityLabel(L10n.string("forum.ranklist.rank_format", rank))
    }
}

extension View {
    func forumThreadReaderOverrideContextMenu(
        onSelect: ((YamiboThreadReaderOverride) -> Void)?
    ) -> some View {
        modifier(ForumThreadReaderOverrideContextMenu(onSelect: onSelect))
    }
}

private struct ForumThreadReaderOverrideContextMenu: ViewModifier {
    let onSelect: ((YamiboThreadReaderOverride) -> Void)?

    func body(content: Content) -> some View {
        if let onSelect {
            content.contextMenu {
                Section(L10n.string("forum.thread.reader_override")) {
                    ForumThreadReaderOverrideButton(
                        title: L10n.string("forum.board.reader_settings.mode.plain"),
                        systemImage: "text.bubble",
                        action: { onSelect(.plainThread) }
                    )
                    ForumThreadReaderOverrideButton(
                        title: L10n.string("forum.board.reader_settings.mode.novel"),
                        systemImage: "book",
                        action: { onSelect(.novel) }
                    )
                    ForumThreadReaderOverrideButton(
                        title: L10n.string("forum.board.reader_settings.mode.manga"),
                        systemImage: "photo.stack",
                        action: { onSelect(.manga) }
                    )
                }
            }
        } else {
            content
        }
    }
}

private struct ForumThreadReaderOverrideButton: View {
    @Environment(\.forumTheme) private var theme
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
        }
    }
}

private struct ForumThreadSummaryMetaView: View {
    @Environment(\.forumTheme) private var theme
    let authorName: String?
    let authorID: String?
    let authorAvatarURL: URL?
    let showsAuthorAvatar: Bool
    let lastActivityText: String?
    let onAuthorTap: (String, String?) -> Void

    var body: some View {
        HStack(spacing: 8) {
            if let authorID {
                Button {
                    onAuthorTap(authorID, authorName)
                } label: {
                    ForumThreadSummaryAuthorView(
                        authorName: authorName,
                        authorAvatarURL: authorAvatarURL,
                        showsAvatar: showsAuthorAvatar
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(authorName ?? L10n.string("forum.thread.author"))
            } else {
                ForumThreadSummaryAuthorView(
                    authorName: authorName,
                    authorAvatarURL: authorAvatarURL,
                    showsAvatar: showsAuthorAvatar
                )
            }

            if let lastActivityText {
                Text(lastActivityText)
                    .font(.caption2)
                    .foregroundStyle(theme.tertiaryText)
                    .lineLimit(1)
            }
        }
    }
}

private struct ForumThreadSummaryAuthorView: View {
    @Environment(\.forumTheme) private var theme
    let authorName: String?
    let authorAvatarURL: URL?
    let showsAvatar: Bool

    var body: some View {
        HStack(spacing: 8) {
            if showsAvatar {
                ForumAvatarView(url: authorAvatarURL, size: 26)
                    .accessibilityHidden(true)
            }

            if let authorName {
                Text(authorName)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(theme.supportingText)
                    .lineLimit(1)
            }
        }
    }
}

private struct ForumThreadSummaryTitleView: View {
    @Environment(\.forumTheme) private var theme
    let title: String
    let isPoll: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            if isPoll {
                Image(systemName: "chart.bar.doc.horizontal")
                    .font(.caption)
                    .foregroundStyle(theme.secondaryText)
            }

            Text(title)
                .font(.body.weight(.semibold))
                .foregroundStyle(theme.primaryText)
                .multilineTextAlignment(.leading)
        }
    }
}

private struct ForumThreadSummaryFooterView: View {
    @Environment(\.forumTheme) private var theme
    let tag: String?
    let viewCount: Int?
    let replyCount: Int?
    let extraMetric: ForumThreadSummaryMetric?

    var body: some View {
        HStack(spacing: 12) {
            if let viewCount {
                Label(String(viewCount), systemImage: "eye")
            }
            if let replyCount {
                Label(String(replyCount), systemImage: "bubble.right")
            }
            if let extraMetric {
                Label(String(extraMetric.value), systemImage: extraMetric.systemImage)
                    .accessibilityLabel(extraMetric.accessibilityLabel)
            }

            Spacer(minLength: 0)

            if let tag {
                Text("#\(tag)")
                    .lineLimit(1)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(theme.selectedFill, in: Capsule())
            }
        }
        .font(.caption)
        .foregroundStyle(theme.secondaryText)
    }
}
