import Foundation
import Testing
@testable import YamiboXCore

struct ForumRouteResolverRankListTests {
    @Test func resolvesDesktopRankListURLWithFilters() {
        #expect(resolve("misc.php?mod=ranklist&type=forum&view=posts&mobile=no")
            == .rankList(ForumRankListTarget(type: .forum, view: "posts")))
        #expect(resolve("misc.php?mod=ranklist&type=thread&view=replies&orderby=thisweek")
            == .rankList(ForumRankListTarget(type: .thread, view: "replies", orderBy: "thisweek")))
        #expect(resolve("misc.php?mod=ranklist&type=member&view=credit&orderby=6")
            == .rankList(ForumRankListTarget(type: .member, view: "credit", orderBy: "6")))
    }

    @Test func resolvesMobileRankListURLWithFilters() {
        #expect(resolve("misc.php?mod=ranklist&type=poll&view=heats&orderby=thisweek&mobile=2")
            == .rankList(ForumRankListTarget(type: .poll, view: "heats", orderBy: "thisweek")))
        #expect(resolve("misc.php?mod=ranklist&type=forum&view=threads&mobile=2")
            == .rankList(ForumRankListTarget(type: .forum, view: "threads")))
    }

    @Test func resolvesBareRankListURLToDefaultTarget() {
        #expect(resolve("misc.php?mod=ranklist") == .rankList(ForumRankListTarget()))
        #expect(resolve("misc.php?mod=ranklist&mobile=2") == .rankList(ForumRankListTarget()))
        #expect(resolve("misc.php?mod=ranklist&mobile=no") == .rankList(ForumRankListTarget()))
    }

    @Test func resolvesAbsoluteRankListURL() throws {
        let url = try #require(YamiboDomain.url(forSitePath: "misc.php?mod=ranklist&type=member&view=credit&mobile=no"))

        #expect(ForumRouteResolver.resolve(url: url) == .rankList(ForumRankListTarget(type: .member, view: "credit")))
    }

    @Test(arguments: ForumRankListType.allCases)
    func resolvesRouteURLOfEveryType(_ type: ForumRankListType) {
        let target = ForumRankListTarget(type: type, view: "heats", orderBy: "thismonth")

        #expect(ForumRouteResolver.resolve(url: target.url) == .rankList(target))
        #expect(ForumRouteResolver.supportsNativePage(target.url))
    }

    @Test(arguments: [
        "misc.php?mod=ranklist&type=blog&mobile=2",
        "misc.php?mod=ranklist&type=blog&view=hot&orderby=thisweek",
        "misc.php?mod=ranklist&type=picture&view=hot&mobile=no"
    ])
    func doesNotResolveUnsupportedRankListTypes(_ path: String) {
        #expect(!isRankList(resolve(path)))
    }

    @Test(arguments: [
        "thread-900101-1-1.html",
        "forum-9001-1.html",
        "space-uid-1001.html"
    ])
    func doesNotResolveRewrittenDesktopLinksAsRankLists(_ path: String) {
        #expect(!isRankList(resolve(path)))
    }

    @Test func stillResolvesTagPages() {
        #expect(resolve("misc.php?mod=tag") == .tag(target: .index, page: 1))
        #expect(resolve("misc.php?mod=tag&id=5&type=thread") == .tag(target: .id("5"), page: 1))
    }

    private func resolve(_ path: String) -> ForumResolvedRoute {
        ForumRouteResolver.resolve(url: URL(string: path, relativeTo: YamiboDomain.baseURL)!)
    }

    private func isRankList(_ route: ForumResolvedRoute) -> Bool {
        if case .rankList = route { return true }
        return false
    }
}
