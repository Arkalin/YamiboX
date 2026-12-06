import Foundation
import Testing
@testable import YamiboXCore

struct ForumRankListHTMLParserTests {
    private typealias Fixture = ForumRankListFixture

    @Test func parsesThreadRepliesRankList() throws {
        let target = ForumRankListTarget(type: .thread, view: "replies", orderBy: "thisweek")
        let page = try ForumRankListHTMLParser.parse(Fixture.threadReplies(), target: target)

        #expect(page.target == target)
        #expect(page.typeOptions.map(OptionSnapshot.init) == OptionSnapshot.typeOptions(selected: .thread))
        #expect(page.viewOptions.map(OptionSnapshot.init) == OptionSnapshot.threadViewOptions(selected: "replies"))
        #expect(page.filterOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("本周", .thread, view: "replies", orderBy: "thisweek", isSelected: true),
            OptionSnapshot("本月", .thread, view: "replies", orderBy: "thismonth"),
            OptionSnapshot("今日", .thread, view: "replies", orderBy: "today"),
            OptionSnapshot("全部", .thread, view: "replies", orderBy: "all")
        ])
        #expect(page.entries.map(EntrySnapshot.init) == [
            EntrySnapshot.thread(1, tid: "900101", title: "示例主题一", author: "测试用户甲", uid: "1001",
                fid: "9001", board: "示例版块甲", metric: metric("回复", 646), date: "2026-11-30 17:53"),
            EntrySnapshot.thread(2, tid: "900102", title: "示例主题二", author: "测试用户乙", uid: "1002",
                fid: "9002", board: "示例版块乙", metric: metric("回复", 598), date: "2026-12-4 21:06"),
            EntrySnapshot.thread(3, tid: "900103", title: "示例主题三", author: "测试用户乙", uid: "1002",
                fid: "9002", board: "示例版块乙", metric: metric("回复", 597), date: "2026-12-5 21:00"),
            EntrySnapshot.thread(4, tid: "900104", title: "示例主题四 & 附录", author: "测试用户丙", uid: "1003",
                fid: "9003", board: "示例版块丙", metric: metric("回复", 31), date: "2026-12-3 21:04")
        ])
        #expect(page.notice == Fixture.notice)
    }

    @Test func parsesThreadViewsRankList() throws {
        let target = ForumRankListTarget(type: .thread, view: "views", orderBy: "thisweek")
        let page = try ForumRankListHTMLParser.parse(Fixture.threadViews(), target: target)

        #expect(page.target == target)
        #expect(page.typeOptions.map(OptionSnapshot.init) == OptionSnapshot.typeOptions(selected: .thread))
        #expect(page.viewOptions.map(OptionSnapshot.init) == OptionSnapshot.threadViewOptions(selected: "views"))
        #expect(page.filterOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("本周", .thread, view: "views", orderBy: "thisweek", isSelected: true),
            OptionSnapshot("本月", .thread, view: "views", orderBy: "thismonth"),
            OptionSnapshot("今日", .thread, view: "views", orderBy: "today"),
            OptionSnapshot("全部", .thread, view: "views", orderBy: "all")
        ])
        #expect(page.entries.map(EntrySnapshot.init) == [
            EntrySnapshot.thread(1, tid: "900101", title: "示例主题一", author: "测试用户甲", uid: "1001",
                fid: "9001", board: "示例版块甲", metric: metric("查看", 12433), date: "2026-11-30 17:53"),
            EntrySnapshot.thread(2, tid: "900105", title: "示例主题五", author: "测试用户丁", uid: "1004",
                fid: "9004", board: "示例版块丁", metric: metric("查看", 8790), date: "2026-12-2 08:15"),
            EntrySnapshot.thread(3, tid: "900103", title: "示例主题三", author: "测试用户乙", uid: "1002",
                fid: "9002", board: "示例版块乙", metric: metric("查看", 5121), date: "2026-12-5 21:00")
        ])
        #expect(page.notice == Fixture.notice)
    }

    @Test func parsesThreadHeatsRankListAndDropsNonIntegerMetrics() throws {
        let target = ForumRankListTarget(type: .thread, view: "heats", orderBy: "thisweek")
        let page = try ForumRankListHTMLParser.parse(Fixture.threadHeats(), target: target)

        #expect(page.target == target)
        #expect(page.typeOptions.map(OptionSnapshot.init) == OptionSnapshot.typeOptions(selected: .thread))
        #expect(page.viewOptions.map(OptionSnapshot.init) == OptionSnapshot.threadViewOptions(selected: "heats"))
        #expect(page.filterOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("本周", .thread, view: "heats", orderBy: "thisweek", isSelected: true),
            OptionSnapshot("本月", .thread, view: "heats", orderBy: "thismonth"),
            OptionSnapshot("今日", .thread, view: "heats", orderBy: "today"),
            OptionSnapshot("全部", .thread, view: "heats", orderBy: "all")
        ])
        #expect(page.entries.map(EntrySnapshot.init) == [
            EntrySnapshot.thread(1, tid: "900101", title: "示例主题一", author: "测试用户甲", uid: "1001",
                fid: "9001", board: "示例版块甲", metric: metric("热度", 649), date: "2026-11-30 17:53"),
            EntrySnapshot.thread(2, tid: "900102", title: "示例主题二", author: "测试用户乙", uid: "1002",
                fid: "9002", board: "示例版块乙", metric: nil, date: "2026-12-4 21:06")
        ])
        #expect(page.notice == Fixture.notice)
    }

    @Test func parsesPollRankList() throws {
        let target = ForumRankListTarget(type: .poll, view: "heats", orderBy: "thisweek")
        let page = try ForumRankListHTMLParser.parse(Fixture.poll(), target: target)

        #expect(page.target == target)
        #expect(page.typeOptions.map(OptionSnapshot.init) == OptionSnapshot.typeOptions(selected: .poll))
        #expect(page.viewOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("热度排行", .poll, view: "heats", orderBy: "thisweek", isSelected: true),
            OptionSnapshot("收藏排行", .poll, view: "favtimes", orderBy: "thisweek"),
            OptionSnapshot("分享排行", .poll, view: "sharetimes", orderBy: "thisweek")
        ])
        #expect(page.filterOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("本周", .poll, view: "heats", orderBy: "thisweek", isSelected: true),
            OptionSnapshot("本月", .poll, view: "heats", orderBy: "thismonth"),
            OptionSnapshot("今日", .poll, view: "heats", orderBy: "today"),
            OptionSnapshot("全部", .poll, view: "heats", orderBy: "all")
        ])
        #expect(page.entries.map(EntrySnapshot.init) == [
            EntrySnapshot(rank: 1, subject: .thread(tid: "900201"), title: "示例投票一",
                          authorName: "测试用户丙", authorID: "1003",
                          avatarURL: Fixture.siteURLString(Fixture.firstPollAvatarPath),
                          details: ["690人参与", "热度 621", "2026-12-5 21:00"]),
            EntrySnapshot(rank: 2, subject: .thread(tid: "900202"), title: "示例投票二",
                          authorName: "测试用户丁", authorID: "1004",
                          avatarURL: Fixture.siteURLString(Fixture.secondPollAvatarPath),
                          details: ["680人参与", "热度 599", "2026-12-4 21:06"]),
            EntrySnapshot(rank: 3, subject: .thread(tid: "900203"), title: "示例投票三",
                          authorName: "测试用户丙", authorID: "1003",
                          avatarURL: Fixture.siteURLString(Fixture.firstPollAvatarPath),
                          details: ["45人参与", "热度 88", "2026-12-1 09:30"])
        ])
        #expect(page.notice == Fixture.notice)
    }

    @Test func parsesForumRankList() throws {
        let target = ForumRankListTarget(type: .forum, view: "threads")
        let page = try ForumRankListHTMLParser.parse(Fixture.forum(), target: target)

        #expect(page.target == target)
        #expect(page.typeOptions.map(OptionSnapshot.init) == OptionSnapshot.typeOptions(selected: .forum))
        #expect(page.viewOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("发帖排行", .forum, view: "threads", isSelected: true),
            OptionSnapshot("回复排行", .forum, view: "posts"),
            OptionSnapshot("最近 24 小时发帖排行", .forum, view: "today")
        ])
        #expect(page.filterOptions.isEmpty)
        #expect(page.entries.map(EntrySnapshot.init) == [
            EntrySnapshot(rank: 1, subject: .board(fid: "9001"), title: "示例版块甲", metric: metric("发帖", 73672), details: []),
            EntrySnapshot(rank: 2, subject: .board(fid: "9002"), title: "示例版块乙", metric: metric("发帖", 55744), details: []),
            EntrySnapshot(rank: 3, subject: .board(fid: "9003"), title: "示例版块丙", metric: metric("发帖", 32317), details: []),
            EntrySnapshot(rank: 4, subject: .board(fid: "9004"), title: "示例版块丁", metric: metric("发帖", 18003), details: [])
        ])
        #expect(page.notice == Fixture.notice)
    }

    @Test func parsesDefaultMemberRankList() throws {
        let target = ForumRankListTarget(type: .member)
        let page = try ForumRankListHTMLParser.parse(Fixture.member(), target: target)

        #expect(page.target == target)
        #expect(page.typeOptions.map(OptionSnapshot.init) == OptionSnapshot.typeOptions(selected: .member))
        #expect(page.viewOptions.map(OptionSnapshot.init) == OptionSnapshot.memberViewOptions(selected: "beauty"))
        #expect(page.filterOptions.isEmpty)
        #expect(page.entries.map(EntrySnapshot.init) == [
            EntrySnapshot(rank: 1, subject: .member(uid: "2001"), title: "示例会员甲",
                          avatarURL: Fixture.siteURLString(Fixture.firstMemberAvatarPath),
                          details: ["粮仓组", "积分数: 204159", "人气: 62133"]),
            EntrySnapshot(rank: 2, subject: .member(uid: "2002"), title: "示例会员乙",
                          avatarURL: Fixture.siteURLString(Fixture.secondMemberAvatarPath),
                          details: ["管理員", "积分数: 61935", "人气: 54351"]),
            EntrySnapshot(rank: 3, subject: .member(uid: "2003"), title: "示例会员丙",
                          avatarURL: Fixture.siteURLString(Fixture.thirdMemberAvatarPath),
                          details: ["积分数: 35791", "人气: 52030"])
        ])
        #expect(page.notice == Fixture.notice)
    }

    @Test func parsesMemberCreditRankListWithOrderFilters() throws {
        let target = ForumRankListTarget(type: .member, view: "credit")
        let page = try ForumRankListHTMLParser.parse(Fixture.memberCredit(), target: target)

        #expect(page.target == target)
        #expect(page.typeOptions.map(OptionSnapshot.init) == OptionSnapshot.typeOptions(selected: .member))
        #expect(page.viewOptions.map(OptionSnapshot.init) == OptionSnapshot.memberViewOptions(selected: "credit"))
        #expect(page.filterOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("全部", .member, view: "credit", orderBy: "all", isSelected: true),
            OptionSnapshot("积分", .member, view: "credit", orderBy: "1"),
            OptionSnapshot("对象", .member, view: "credit", orderBy: "6")
        ])
        #expect(page.entries.map(EntrySnapshot.init) == [
            EntrySnapshot(rank: 1, subject: .member(uid: "3001"), title: "示例会员丁",
                          avatarURL: Fixture.siteURLString(Fixture.firstCreditAvatarPath),
                          details: ["貴賓", "积分数: 460735"]),
            EntrySnapshot(rank: 2, subject: .member(uid: "3002"), title: "示例会员戊",
                          avatarURL: Fixture.siteURLString(Fixture.secondCreditAvatarPath),
                          details: ["粮仓组", "积分数: 300512"]),
            EntrySnapshot(rank: 3, subject: .member(uid: "3003"), title: "示例会员己",
                          avatarURL: Fixture.siteURLString(Fixture.thirdCreditAvatarPath),
                          details: ["积分数: 61892"])
        ])
        #expect(page.notice == Fixture.notice)
    }

    @Test func parsesEmptyActivityRankList() throws {
        let target = ForumRankListTarget(type: .activity, view: "heats", orderBy: "thismonth")
        let page = try ForumRankListHTMLParser.parse(Fixture.activityWithoutEntries(), target: target)

        #expect(page.target == target)
        #expect(page.typeOptions.map(OptionSnapshot.init) == OptionSnapshot.typeOptions(selected: .activity))
        #expect(page.viewOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("热度排行", .activity, view: "heats", orderBy: "thismonth", isSelected: true),
            OptionSnapshot("收藏排行", .activity, view: "favtimes", orderBy: "thismonth"),
            OptionSnapshot("分享排行", .activity, view: "sharetimes", orderBy: "thismonth")
        ])
        #expect(page.filterOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("本月", .activity, view: "heats", orderBy: "thismonth", isSelected: true),
            OptionSnapshot("本周", .activity, view: "heats", orderBy: "thisweek"),
            OptionSnapshot("今日", .activity, view: "heats", orderBy: "today"),
            OptionSnapshot("全部", .activity, view: "heats", orderBy: "all")
        ])
        #expect(page.entries.isEmpty)
        #expect(page.notice == Fixture.notice)
    }

    @Test func skipsUnsupportedAndDuplicateTypeLinks() throws {
        let target = ForumRankListTarget(type: .thread, view: "replies", orderBy: "thisweek")
        let page = try ForumRankListHTMLParser.parse(Fixture.threadReplies(includingExtraTypeLinks: true), target: target)

        #expect(page.typeOptions.map(OptionSnapshot.init) == OptionSnapshot.typeOptions(selected: .thread))
    }

    @Test func keepsFirstOccurrenceOfDuplicateSubjects() throws {
        let target = ForumRankListTarget(type: .thread, view: "replies", orderBy: "thisweek")
        let page = try ForumRankListHTMLParser.parse(Fixture.threadWithDuplicateRows(), target: target)

        #expect(page.entries.map(EntrySnapshot.init) == [
            EntrySnapshot.thread(1, tid: "900101", title: "示例主题一", author: "测试用户甲", uid: "1001",
                fid: "9001", board: "示例版块甲", metric: metric("回复", 646), date: "2026-11-30 17:53"),
            EntrySnapshot.thread(3, tid: "900102", title: "示例主题二", author: "测试用户乙", uid: "1002",
                fid: "9002", board: "示例版块乙", metric: metric("回复", 598), date: "2026-12-4 21:06")
        ])
    }

    @Test func rejectsPagesWithoutRankListStructure() {
        #expect(throws: (any Error).self) {
            try ForumRankListHTMLParser.parse(Fixture.nonRankListPage, target: ForumRankListTarget())
        }
    }
}

private func metric(_ label: String, _ value: Int) -> ForumRankListMetric {
    ForumRankListMetric(label: label, value: value)
}

private struct OptionSnapshot: Equatable {
    var title: String
    var target: ForumRankListTarget
    var isSelected: Bool

    init(_ option: ForumRankListOption) {
        title = option.title
        target = option.target
        isSelected = option.isSelected
    }

    init(
        _ title: String,
        _ type: ForumRankListType,
        view: String? = nil,
        orderBy: String? = nil,
        isSelected: Bool = false
    ) {
        self.title = title
        target = ForumRankListTarget(type: type, view: view, orderBy: orderBy)
        self.isSelected = isSelected
    }

    static func typeOptions(selected: ForumRankListType) -> [OptionSnapshot] {
        [
            OptionSnapshot("用户", .member, isSelected: selected == .member),
            OptionSnapshot("帖子", .thread, view: "replies", orderBy: "thisweek", isSelected: selected == .thread),
            OptionSnapshot("投票", .poll, view: "heats", orderBy: "thisweek", isSelected: selected == .poll),
            OptionSnapshot("活动", .activity, view: "heats", orderBy: "thismonth", isSelected: selected == .activity),
            OptionSnapshot("版块", .forum, view: "threads", isSelected: selected == .forum)
        ]
    }

    static func threadViewOptions(selected: String) -> [OptionSnapshot] {
        [
            ("回复排行", "replies"),
            ("查看排行", "views"),
            ("分享排行", "sharetimes"),
            ("收藏排行", "favtimes"),
            ("热度排行", "heats")
        ].map { title, view in
            OptionSnapshot(title, .thread, view: view, orderBy: "thisweek", isSelected: view == selected)
        }
    }

    static func memberViewOptions(selected: String) -> [OptionSnapshot] {
        [
            ("美女排行", "beauty"),
            ("帅哥排行", "handsome"),
            ("积分排行", "credit"),
            ("好友数排行", "friendnum"),
            ("邀请排行", "invite"),
            ("发帖数排行", "post"),
            ("日志数排行", "blog"),
            ("在线时间排行", "onlinetime")
        ].map { title, view in
            OptionSnapshot(title, .member, view: view, isSelected: view == selected)
        }
    }
}

private struct EntrySnapshot: Equatable {
    var rank: Int
    var subject: ForumRankListSubject
    var title: String
    var authorName: String?
    var authorID: String?
    var avatarURL: String?
    var boardID: String?
    var boardName: String?
    var metric: ForumRankListMetric?
    var details: [String]

    init(
        rank: Int,
        subject: ForumRankListSubject,
        title: String,
        authorName: String? = nil,
        authorID: String? = nil,
        avatarURL: String? = nil,
        boardID: String? = nil,
        boardName: String? = nil,
        metric: ForumRankListMetric? = nil,
        details: [String]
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

    init(_ entry: ForumRankListEntry) {
        self.init(
            rank: entry.rank,
            subject: entry.subject,
            title: entry.title,
            authorName: entry.authorName,
            authorID: entry.authorID,
            avatarURL: entry.avatarURL?.absoluteString,
            boardID: entry.boardID,
            boardName: entry.boardName,
            metric: entry.metric,
            details: entry.details
        )
    }

    static func thread(
        _ rank: Int,
        tid: String,
        title: String,
        author: String,
        uid: String,
        fid: String,
        board: String,
        metric: ForumRankListMetric?,
        date: String
    ) -> EntrySnapshot {
        EntrySnapshot(
            rank: rank,
            subject: .thread(tid: tid),
            title: title,
            authorName: author,
            authorID: uid,
            boardID: fid,
            boardName: board,
            metric: metric,
            details: [date]
        )
    }
}
