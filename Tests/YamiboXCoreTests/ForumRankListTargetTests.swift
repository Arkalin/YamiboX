import Foundation
import Testing
@testable import YamiboXCore

struct ForumRankListTargetTests {
    @Test func parsesRelativeDesktopRankListURLWithAllFilters() {
        #expect(target("misc.php?mod=ranklist&type=thread&view=replies&orderby=thisweek")
            == ForumRankListTarget(type: .thread, view: "replies", orderBy: "thisweek"))
        #expect(target("misc.php?mod=ranklist&type=thread&view=replies&orderby=thisweek&mobile=no")
            == ForumRankListTarget(type: .thread, view: "replies", orderBy: "thisweek"))
    }

    @Test func parsesMobileRankListURL() {
        #expect(target("misc.php?mod=ranklist&type=poll&view=heats&orderby=thisweek&mobile=2")
            == ForumRankListTarget(type: .poll, view: "heats", orderBy: "thisweek"))
    }

    @Test func parsesAbsoluteRankListURL() throws {
        let url = try #require(YamiboDomain.url(forSitePath: "misc.php?mod=ranklist&type=member&view=credit&orderby=1&mobile=no"))

        #expect(ForumRankListTarget(url: url) == ForumRankListTarget(type: .member, view: "credit", orderBy: "1"))
    }

    @Test func parsesEverySupportedType() {
        for type in ForumRankListType.allCases {
            #expect(target("misc.php?mod=ranklist&type=\(type.rawValue)") == ForumRankListTarget(type: type))
            #expect(target("misc.php?mod=ranklist&type=\(type.rawValue)&mobile=no") == ForumRankListTarget(type: type))
        }
    }

    @Test func defaultsMissingTypeToThread() {
        #expect(target("misc.php?mod=ranklist") == ForumRankListTarget())
        #expect(target("misc.php?mod=ranklist&mobile=no") == ForumRankListTarget(type: .thread))
        #expect(target("misc.php?mod=ranklist&view=views&orderby=today")
            == ForumRankListTarget(type: .thread, view: "views", orderBy: "today"))
    }

    @Test func treatsBlankFiltersAsServerDefaults() {
        #expect(target("misc.php?mod=ranklist&type=forum&view=&orderby=&mobile=no") == ForumRankListTarget(type: .forum))
        #expect(target("misc.php?mod=ranklist&type=member&view=credit&orderby=") == ForumRankListTarget(type: .member, view: "credit"))
    }

    @Test func ignoresUnrelatedQueryItems() {
        #expect(target("misc.php?mod=ranklist&type=poll&view=heats&orderby=thisweek&mobile=no&page=3")
            == ForumRankListTarget(type: .poll, view: "heats", orderBy: "thisweek"))
    }

    @Test(arguments: [
        "misc.php?mod=ranklist&type=blog&view=hot&orderby=thisweek",
        "misc.php?mod=ranklist&type=picture&view=hot&orderby=thisweek&mobile=no",
        "misc.php?mod=ranklist&type=group&view=credit",
        "misc.php?mod=ranklist&type=blog&mobile=2"
    ])
    func rejectsUnsupportedTypes(_ path: String) {
        #expect(target(path) == nil)
    }

    @Test(arguments: [
        "misc.php?mod=tag&type=thread",
        "misc.php?type=thread&view=replies",
        "forum.php?mod=ranklist&type=thread",
        "home.php?mod=space&uid=1001&mobile=no",
        "thread-900101-1-1.html",
        "space-uid-1001.html",
        "forum-9001-1.html"
    ])
    func rejectsNonRankListURLs(_ path: String) {
        #expect(target(path) == nil)
    }

    @Test(arguments: [
        ForumRankListTarget(),
        ForumRankListTarget(type: .member),
        ForumRankListTarget(type: .member, view: "credit"),
        ForumRankListTarget(type: .member, view: "credit", orderBy: "6"),
        ForumRankListTarget(type: .thread, view: "replies", orderBy: "thisweek"),
        ForumRankListTarget(type: .poll, view: "heats", orderBy: "all"),
        ForumRankListTarget(type: .activity, view: "heats", orderBy: "thismonth"),
        ForumRankListTarget(type: .forum, view: "posts")
    ])
    func roundTripsThroughURL(_ target: ForumRankListTarget) {
        #expect(ForumRankListTarget(url: target.url) == target)
    }

    @Test func routeURLIncludesProvidedFiltersAndDesktopFlag() {
        let url = ForumRankListTarget(type: .poll, view: "heats", orderBy: "thisweek").url

        expectForumOrigin(url)
        #expect(url.path == "/misc.php")
        #expect(queryItems(of: url) == [
            "mod": "ranklist",
            "type": "poll",
            "view": "heats",
            "orderby": "thisweek",
            "mobile": "no"
        ])
    }

    @Test func routeURLOmitsMissingFilters() {
        let memberURL = ForumRankListTarget(type: .member).url
        let defaultURL = ForumRankListTarget().url
        let viewOnlyURL = ForumRankListTarget(type: .forum, view: "threads").url
        let orderOnlyURL = ForumRankListTarget(type: .thread, orderBy: "today").url

        expectForumOrigin(memberURL)
        #expect(memberURL.path == "/misc.php")
        #expect(queryItems(of: memberURL) == ["mod": "ranklist", "type": "member", "mobile": "no"])
        #expect(queryItems(of: defaultURL) == ["mod": "ranklist", "type": "thread", "mobile": "no"])
        #expect(queryItems(of: viewOnlyURL) == ["mod": "ranklist", "type": "forum", "view": "threads", "mobile": "no"])
        #expect(queryItems(of: orderOnlyURL) == ["mod": "ranklist", "type": "thread", "orderby": "today", "mobile": "no"])
    }

    @Test func routeCaseMatchesTargetURLAndIsRetryableRead() {
        let target = ForumRankListTarget(type: .thread, view: "views", orderBy: "today")
        let route = YamiboRoute.rankList(target)

        #expect(route.url == target.url)
        #expect(route.requestDefinition.effect == .read)
        #expect(route.requestDefinition.allowsAutomaticRetry)
    }

    private func target(_ path: String) -> ForumRankListTarget? {
        ForumRankListTarget(url: URL(string: path, relativeTo: YamiboDomain.baseURL)!)
    }

    private func queryItems(of url: URL) -> [String: String] {
        let items = URLComponents(url: url, resolvingAgainstBaseURL: true)?.queryItems ?? []
        #expect(Set(items.map(\.name)).count == items.count)
        return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
    }

    private func expectForumOrigin(_ url: URL) {
        #expect(url.scheme == YamiboDomain.baseURL.scheme)
        #expect(url.host == YamiboDomain.baseURL.host)
        #expect(url.port == YamiboDomain.baseURL.port)
    }
}
