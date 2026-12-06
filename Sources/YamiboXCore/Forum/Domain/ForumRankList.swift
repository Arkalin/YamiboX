import Foundation

public enum ForumRankListType: String, CaseIterable, Hashable, Sendable {
    case member, thread, poll, activity, forum
}

public struct ForumRankListTarget: Hashable, Sendable {
    public var type: ForumRankListType
    public var view: String?
    public var orderBy: String?

    public static let landing = ForumRankListTarget(type: .thread, view: "replies", orderBy: "thisweek")

    public init(type: ForumRankListType = .thread, view: String? = nil, orderBy: String? = nil) {
        self.type = type
        self.view = view?.nilIfBlank
        self.orderBy = orderBy?.nilIfBlank
    }

    public init?(url: URL) {
        guard let resolved = URL(string: url.absoluteString, relativeTo: YamiboDomain.baseURL)?.absoluteURL,
              resolved.path == "/misc.php",
              let items = URLComponents(url: resolved, resolvingAgainstBaseURL: false)?.queryItems,
              items.first(where: { $0.name == "mod" })?.value == "ranklist" else { return nil }
        func value(_ name: String) -> String? {
            items.first { $0.name == name }?.value?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfBlank
        }
        let type: ForumRankListType
        if let rawType = value("type") {
            guard let supported = ForumRankListType(rawValue: rawType) else { return nil }
            type = supported
        } else {
            type = .thread
        }
        self.init(type: type, view: value("view"), orderBy: value("orderby"))
    }

    public var url: URL {
        YamiboRoute.rankList(self).url
    }
}

public struct ForumRankListOption: Identifiable, Hashable, Sendable {
    public var id: ForumRankListTarget { target }
    public var title: String
    public var target: ForumRankListTarget
    public var isSelected: Bool

    public init(title: String, target: ForumRankListTarget, isSelected: Bool) {
        self.title = title
        self.target = target
        self.isSelected = isSelected
    }
}

public enum ForumRankListSubject: Hashable, Sendable {
    case thread(tid: String)
    case board(fid: String)
    case member(uid: String)
}

public struct ForumRankListMetric: Hashable, Sendable {
    public var label: String
    public var value: Int

    public init(label: String, value: Int) {
        self.label = label
        self.value = value
    }
}

public struct ForumRankListEntry: Identifiable, Equatable, Sendable {
    public var id: ForumRankListSubject { subject }
    public var rank: Int
    public var subject: ForumRankListSubject
    public var title: String
    public var authorName: String?
    public var authorID: String?
    public var avatarURL: URL?
    public var boardID: String?
    public var boardName: String?
    public var metric: ForumRankListMetric?
    public var details: [String]

    public init(
        rank: Int,
        subject: ForumRankListSubject,
        title: String,
        authorName: String? = nil,
        authorID: String? = nil,
        avatarURL: URL? = nil,
        boardID: String? = nil,
        boardName: String? = nil,
        metric: ForumRankListMetric? = nil,
        details: [String] = []
    ) {
        self.rank = rank
        self.subject = subject
        self.title = title
        self.authorName = authorName
        self.authorID = authorID
        self.avatarURL = avatarURL
        self.boardID = boardID
        self.boardName = boardName
        self.metric = metric
        self.details = details
    }
}

public struct ForumRankListPage: Equatable, Sendable {
    public var target: ForumRankListTarget
    public var typeOptions: [ForumRankListOption]
    public var viewOptions: [ForumRankListOption]
    public var filterOptions: [ForumRankListOption]
    public var entries: [ForumRankListEntry]
    public var notice: String?

    public init(
        target: ForumRankListTarget,
        typeOptions: [ForumRankListOption] = [],
        viewOptions: [ForumRankListOption] = [],
        filterOptions: [ForumRankListOption] = [],
        entries: [ForumRankListEntry] = [],
        notice: String? = nil
    ) {
        self.target = target
        self.typeOptions = typeOptions
        self.viewOptions = viewOptions
        self.filterOptions = filterOptions
        self.entries = entries
        self.notice = notice
    }
}

public protocol ForumRankListLoading: Sendable {
    func fetchRankList(target: ForumRankListTarget) async throws -> ForumRankListPage
}
