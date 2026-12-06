import Foundation
@testable import YamiboXCore

enum ForumRankListFixture {
    static let notice = "排行榜数据已被缓存，上次于 2026-12-6 18:38 被更新，下次将于 2026-12-6 23:38 进行更新"
    static let nonRankListPage = "<html><body><p>hi</p></body></html>"

    static let firstPollAvatarPath = "uc_server/data/avatar/000/00/10/03_avatar_small.jpg"
    static let secondPollAvatarPath = "uc_server/data/avatar/000/00/10/04_avatar_small.jpg"
    static let firstMemberAvatarPath = "uc_server/data/avatar/000/00/20/01_avatar_small.jpg"
    static let secondMemberAvatarPath = "uc_server/data/avatar/000/00/20/02_avatar_small.jpg"
    static let thirdMemberAvatarPath = "uc_server/data/avatar/000/00/20/03_avatar_small.jpg"
    static let firstCreditAvatarPath = "uc_server/data/avatar/000/00/30/01_avatar_small.jpg"
    static let secondCreditAvatarPath = "uc_server/data/avatar/000/00/30/02_avatar_small.jpg"
    static let thirdCreditAvatarPath = "uc_server/data/avatar/000/00/30/03_avatar_small.jpg"

    static func siteURLString(_ path: String) -> String {
        YamiboDomain.url(forSitePath: path)!.absoluteString
    }

    static func threadReplies(includingExtraTypeLinks: Bool = false) -> String {
        threadPage(view: "replies", headerLabel: "回复", includingExtraTypeLinks: includingExtraTypeLinks, rows: [
            threadRow(rank: 1, tid: "900101", title: "示例主题一", fid: "9001", board: "示例版块甲",
                      uid: "1001", author: "测试用户甲", date: "2026-11-30 17:53", value: "646"),
            threadRow(rank: 2, tid: "900102", title: "示例主题二", fid: "9002", board: "示例版块乙",
                      uid: "1002", author: "测试用户乙", date: "2026-12-4 21:06", value: "598"),
            threadRow(rank: 3, tid: "900103", title: "示例主题三", fid: "9002", board: "示例版块乙",
                      uid: "1002", author: "测试用户乙", date: "2026-12-5 21:00", value: "597"),
            threadRow(rank: 4, tid: "900104", title: "示例主题四 &amp; 附录", fid: "9003", board: "示例版块丙",
                      uid: "1003", author: "测试用户丙", date: "2026-12-3 21:04", value: "31", links: .query)
        ])
    }

    static func threadViews() -> String {
        threadPage(view: "views", headerLabel: "查看\n", rows: [
            threadRow(rank: 1, tid: "900101", title: "示例主题一", fid: "9001", board: "示例版块甲",
                      uid: "1001", author: "测试用户甲", date: "2026-11-30 17:53", value: "12433", multilineValue: true),
            threadRow(rank: 2, tid: "900105", title: "示例主题五", fid: "9004", board: "示例版块丁",
                      uid: "1004", author: "测试用户丁", date: "2026-12-2 08:15", value: "8790", multilineValue: true),
            threadRow(rank: 3, tid: "900103", title: "示例主题三", fid: "9002", board: "示例版块乙",
                      uid: "1002", author: "测试用户乙", date: "2026-12-5 21:00", value: "5121", multilineValue: true)
        ])
    }

    static func threadHeats() -> String {
        threadPage(view: "heats", headerLabel: "热度\n", rows: [
            threadRow(rank: 1, tid: "900101", title: "示例主题一", fid: "9001", board: "示例版块甲",
                      uid: "1001", author: "测试用户甲", date: "2026-11-30 17:53", value: "649", multilineValue: true),
            threadRow(rank: 2, tid: "900102", title: "示例主题二", fid: "9002", board: "示例版块乙",
                      uid: "1002", author: "测试用户乙", date: "2026-12-4 21:06", value: "--", multilineValue: true)
        ])
    }

    static func threadWithDuplicateRows() -> String {
        threadPage(view: "replies", headerLabel: "回复", rows: [
            threadRow(rank: 1, tid: "900101", title: "示例主题一", fid: "9001", board: "示例版块甲",
                      uid: "1001", author: "测试用户甲", date: "2026-11-30 17:53", value: "646"),
            threadRow(rank: 2, tid: "900101", title: "示例主题一（重复）", fid: "9001", board: "示例版块甲",
                      uid: "1001", author: "测试用户甲", date: "2026-11-30 17:53", value: "640", links: .query),
            threadRow(rank: 3, tid: "900102", title: "示例主题二", fid: "9002", board: "示例版块乙",
                      uid: "1002", author: "测试用户乙", date: "2026-12-4 21:06", value: "598")
        ])
    }

    static func poll() -> String {
        let tabs = [("热度排行", "heats"), ("收藏排行", "favtimes"), ("分享排行", "sharetimes")].map { title, view in
            viewTab(title, "type=poll&amp;view=\(view)&amp;orderby=thisweek", isSelected: view == "heats")
        }
        let periods = periodLinks(type: "poll", view: "heats", periods: weekFirstPeriods, selected: "thisweek")
        let items = [
            pollItem(rank: 1, tid: "900201", title: "示例投票一", uid: "1003", author: "测试用户丙",
                     avatar: siteURLString(firstPollAvatarPath), joins: 690, heat: 621, date: "2026-12-5 21:00"),
            pollItem(rank: 2, tid: "900202", title: "示例投票二", uid: "1004", author: "测试用户丁",
                     avatar: siteURLString(secondPollAvatarPath), joins: 680, heat: 599, date: "2026-12-4 21:06"),
            pollItem(rank: 3, tid: "900203", title: "示例投票三", uid: "1003", author: "测试用户丙",
                     avatar: siteURLString(firstPollAvatarPath), joins: 45, heat: 88, date: "2026-12-1 09:30",
                     links: .query)
        ]
        return page(heading: "投票排行", selectedType: .poll, viewTabs: tabs, content: """
        <p id="before" class="tbmu">
        \(periods)
        </p>
        <ul class="el pll">\(items.joined(separator: "\n"))
        </ul>
        <div class="pgs cl mtm"></div>
        """)
    }

    static func activityWithoutEntries() -> String {
        let tabs = [("热度排行", "heats"), ("收藏排行", "favtimes"), ("分享排行", "sharetimes")].map { title, view in
            viewTab(title, "type=activity&amp;view=\(view)&amp;orderby=thismonth", isSelected: view == "heats")
        }
        let periods = periodLinks(type: "activity", view: "heats", periods: monthFirstPeriods, selected: "thismonth")
        return page(heading: "活动排行", selectedType: .activity, viewTabs: tabs, content: """
        <p id="before" class="tbmu">
        \(periods)
        </p>
        <div class="emp">没有相关数据</div>
        """)
    }

    static func forum() -> String {
        let tabs = [("发帖排行", "threads"), ("回复排行", "posts"), ("最近 24 小时发帖排行", "today")].map { title, view in
            viewTab(title, "type=forum&amp;view=\(view)", isSelected: view == "threads")
        }
        let rows = [
            boardRow(rank: 1, fid: "9001", name: "示例版块甲", count: "73672"),
            boardRow(rank: 2, fid: "9002", name: "示例版块乙", count: "55744"),
            boardRow(rank: 3, fid: "9003", name: "示例版块丙", count: "32317", links: .query),
            boardRow(rank: 4, fid: "9004", name: "示例版块丁", count: "18003")
        ]
        return page(heading: "版块排行", selectedType: .forum, viewTabs: tabs, content: """
        <div class="tl">
        <table cellspacing="0" cellpadding="0">
        <tr>
        <td class="icn" height="36">&nbsp;</td>
        <th>版块</th>
        <td width="100">
        发帖</td>
        </tr>\(rows.joined(separator: "\n"))
        </table>
        </div>
        """)
    }

    static func member() -> String {
        let items = [
            memberItem(rank: 1, uid: "2001", name: "示例会员甲", color: "#9932cc", avatar: firstMemberAvatarPath,
                       group: "粮仓组", stats: "积分数: 204159人气: 62133"),
            memberItem(rank: 2, uid: "2002", name: "示例会员乙", color: "#F90808", avatar: secondMemberAvatarPath,
                       group: "管理員", stats: "积分数: 61935人气: 54351"),
            memberItem(rank: 3, uid: "2003", name: "示例会员丙", color: "#333333", avatar: thirdMemberAvatarPath,
                       group: nil, stats: "积分数: 35791人气: 52030", links: .query)
        ]
        return page(
            heading: "用户排行",
            selectedType: .member,
            hasContentID: true,
            viewTabs: memberViewTabs(selected: "beauty"),
            content: """
            \(memberScript)
            <div class="xld xlda hasrank">\(items.joined(separator: "\n"))
            </div>
            """
        )
    }

    static func memberCredit() -> String {
        let items = [
            memberItem(rank: 1, uid: "3001", name: "示例会员丁", color: "#F106C2",
                       avatar: siteURLString(firstCreditAvatarPath), group: "貴賓", stats: "积分数: 460735"),
            memberItem(rank: 2, uid: "3002", name: "示例会员戊", color: "#9932cc",
                       avatar: siteURLString(secondCreditAvatarPath), group: "粮仓组", stats: "积分数: 300512"),
            memberItem(rank: 3, uid: "3003", name: "示例会员己", color: "#333333",
                       avatar: siteURLString(thirdCreditAvatarPath), group: nil, stats: "积分数: 61892")
        ]
        return page(
            heading: "用户排行",
            selectedType: .member,
            hasContentID: true,
            viewTabs: memberViewTabs(selected: "credit"),
            content: """
            \(memberScript)
            <p id="orderby" class="tbmu">
            <a href="misc.php?mod=ranklist&amp;type=member&amp;view=credit&amp;orderby=all" id="all" class="a">全部</a>
            <span class="pipe">|</span><a href="misc.php?mod=ranklist&amp;type=member&amp;view=credit&amp;orderby=1" id="1">积分</a>
            <span class="pipe">|</span><a href="misc.php?mod=ranklist&amp;type=member&amp;view=credit&amp;orderby=6" id="6">对象</a>
            </p>
            <div class="xld xlda hasrank">\(items.joined(separator: "\n"))
            </div>
            """
        )
    }

    private enum LinkStyle {
        case rewritten
        case query

        func thread(_ tid: String) -> String {
            switch self {
            case .rewritten: "thread-\(tid)-1-1.html"
            case .query: "forum.php?mod=viewthread&amp;tid=\(tid)"
            }
        }

        func board(_ fid: String) -> String {
            switch self {
            case .rewritten: "forum-\(fid)-1.html"
            case .query: "forum.php?mod=forumdisplay&amp;fid=\(fid)"
            }
        }

        func space(_ uid: String) -> String {
            switch self {
            case .rewritten: "space-uid-\(uid).html"
            case .query: "home.php?mod=space&amp;uid=\(uid)"
            }
        }
    }

    private static let weekFirstPeriods = [
        ("thisweek", "604800", "本周"),
        ("thismonth", "2592000", "本月"),
        ("today", "86400", "今日"),
        ("all", "all", "全部")
    ]

    private static let monthFirstPeriods = [
        ("thismonth", "2592000", "本月"),
        ("thisweek", "604800", "本周"),
        ("today", "86400", "今日"),
        ("all", "all", "全部")
    ]

    private static let memberScript = """
    <script type="text/javascript">
    function checkCredit(id) {
    var maxCredit = parseInt();
    var idval = parseInt($(id).value);
    if(/^(\\d+)$/.test(idval) == false) {
    showDialog('您所填写的不是一个合法数值', 'notice', '提示信息', null, 0);
    return false;
    } else if(idval < 1) {
    showDialog('您所填写的不能小于1', 'notice', '提示信息', null, 0);
    return false;
    }
    return true;
    }
    </script>
    """

    private static func threadPage(
        view: String,
        headerLabel: String,
        includingExtraTypeLinks: Bool = false,
        rows: [String]
    ) -> String {
        let views = [
            ("回复排行", "replies"),
            ("查看排行", "views"),
            ("分享排行", "sharetimes"),
            ("收藏排行", "favtimes"),
            ("热度排行", "heats")
        ]
        let tabs = views.map { title, value in
            viewTab(title, "type=thread&amp;view=\(value)&amp;orderby=thisweek", isSelected: value == view)
        }
        let periods = periodLinks(type: "thread", view: view, periods: weekFirstPeriods, selected: "thisweek")
        return page(
            heading: "帖子排行",
            selectedType: .thread,
            includingExtraTypeLinks: includingExtraTypeLinks,
            viewTabs: tabs,
            content: """
            <p id="before" class="tbmu bw0">
            \(periods)
            </p>
            <div class="tl">
            <table cellspacing="0" cellpadding="0">
            <tbody>
            <tr class="th">
            <td class="icn">&nbsp;</td>
            <th>主题</th>
            <td class="frm">版块</td>
            <td class="by">作者</td>
            <td width="60">
            \(headerLabel)</td>
            </tr>
            </tbody>\(rows.joined(separator: "\n"))
            </table>
            </div>
            """
        )
    }

    private static func page(
        heading: String,
        selectedType: ForumRankListType,
        includingExtraTypeLinks: Bool = false,
        hasContentID: Bool = false,
        viewTabs: [String],
        content: String
    ) -> String {
        let contentID = hasContentID ? " id=\"ct\"" : ""
        return """
        <!DOCTYPE html>
        <html>
        <head>
        <meta charset="utf-8" />
        <meta name="renderer" content="webkit" />
        <meta http-equiv="X-UA-Compatible" content="IE=edge" />
        <title>\(heading) - 排行榜 -  示例论坛 -  Powered by Discuz!</title>
        </head>
        <body id="nv_forum" class="pg_ranklist" onkeydown="if(event.keyCode==27) return false;">
        <div id="append_parent"></div><div id="ajaxwaitid"></div>
        <ul id="scbar_type_menu" class="p_pop" style="display: none;"><li><a href="javascript:;" rel="user">用户</a></li></ul>
        <div id="wp" class="wp">
        <div id="pt" class="bm cl">
        <div class="z">
        <a href="./" class="nvhm" title="首页">示例论坛</a> <em>&rsaquo;</em>
        <a href="misc.php?mod=ranklist">排行</a> <em>&rsaquo;</em>
        \(heading)
        </div>
        </div>

        <style id="diy_style" type="text/css"></style>

        <!--[diy=diyranklisttop]--><div id="diyranklisttop" class="area"></div><!--[/diy]-->

        <div\(contentID) class="ct2_a wp cl">
        <div class="mn">
        <!--[diy=diycontenttop]--><div id="diycontenttop" class="area"></div><!--[/diy]-->
        <div class="bm bw0">
        <h1 class="mt">\(heading)</h1>
        <ul class="tb cl">
        \(viewTabs.joined(separator: "\n"))
        </ul>
        \(content)
        <div class="notice">\(notice)</div>
        </div>
        <!--[diy=diycontentbottom]--><div id="diycontentbottom" class="area"></div><!--[/diy]-->
        </div>

        <div class="appl">
        <!--[diy=diysidetop]--><div id="diysidetop" class="area"></div><!--[/diy]--><div class="tbn">
        <h2 class="mt bbda">排行榜</h2>
        <ul>
        \(typeNavigation(selected: selectedType, includingExtraTypeLinks: includingExtraTypeLinks))
        </ul>
        </div><!--[diy=diysidebottom]--><div id="diysidebottom" class="area"></div><!--[/diy]-->
        </div>
        </div>

        <!--[diy=diyranklistbottom]--><div id="diyranklistbottom" class="area"></div><!--[/diy]--></div>
        <div id="ft" class="wp cl">
        <div id="flk" class="y">
        <p>
        <a href="archiver/" >Archiver</a><span class="pipe">|</span><a href="forum.php?showmobile=yes" >手机版</a>
        </p>
        </div>
        </div>
        </body>
        </html>
        """
    }

    private static func typeNavigation(selected: ForumRankListType, includingExtraTypeLinks: Bool) -> String {
        func item(_ type: ForumRankListType, _ query: String, _ title: String) -> String {
            let itemClass = type == selected ? "cl a" : "cl"
            return "<li class=\"\(itemClass)\"><a href=\"misc.php?mod=ranklist&amp;\(query)\">\(title)</a></li>"
        }
        func extra(_ query: String, _ title: String) -> String {
            "<li class=\"cl\"><a href=\"misc.php?mod=ranklist&amp;\(query)\">\(title)</a></li>"
        }
        var items = [
            "<li class=\"cl\"><a href=\"misc.php?mod=ranklist\">全部</a></li>",
            item(.member, "type=member", "用户"),
            item(.thread, "type=thread&amp;view=replies&amp;orderby=thisweek", "帖子")
        ]
        if includingExtraTypeLinks {
            items.append(extra("type=blog&amp;view=hot&amp;orderby=thisweek", "日志"))
        }
        items.append(item(.poll, "type=poll&amp;view=heats&amp;orderby=thisweek", "投票"))
        items.append(item(.activity, "type=activity&amp;view=heats&amp;orderby=thismonth", "活动"))
        if includingExtraTypeLinks {
            items.append(extra("type=picture&amp;view=hot&amp;orderby=thisweek", "图片"))
            items.append(extra("type=group&amp;view=credit", "群组"))
            items.append(extra("type=thread&amp;view=replies&amp;orderby=thisweek&amp;mobile=no", "热门帖子"))
        }
        items.append(item(.forum, "type=forum&amp;view=threads", "版块"))
        return items.joined(separator: "\n")
    }

    private static func viewTab(_ title: String, _ query: String, isSelected: Bool) -> String {
        let itemClass = isSelected ? " class=\"a\"" : ""
        return "<li\(itemClass)><a href=\"misc.php?mod=ranklist&amp;\(query)\">\(title)</a></li>"
    }

    private static func periodLinks(
        type: String,
        view: String,
        periods: [(String, String, String)],
        selected: String
    ) -> String {
        periods.map { orderBy, id, title in
            let mark = orderBy == selected ? "class=\"a\" " : " "
            return "<a href=\"misc.php?mod=ranklist&amp;type=\(type)&amp;view=\(view)&amp;orderby=\(orderBy)\" id=\"\(id)\" \(mark)/>\(title)</a>"
        }
        .joined(separator: "<span class=\"pipe\">|</span>\n")
    }

    private static func memberViewTabs(selected: String) -> [String] {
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
            viewTab(title, "type=member&amp;view=\(view)", isSelected: view == selected)
        }
    }

    private static func rankClass(_ rank: Int) -> String {
        rank <= 3 ? "ranks ranks_\(rank)" : "ranks"
    }

    private static func threadRow(
        rank: Int,
        tid: String,
        title: String,
        fid: String,
        board: String,
        uid: String,
        author: String,
        date: String,
        value: String,
        links: LinkStyle = .rewritten,
        multilineValue: Bool = false
    ) -> String {
        let valueEnd = multilineValue ? "\n" : ""
        return """
        <tr>
        <td class="icn"><span class="\(rankClass(rank))">\(rank)</span></td>
        <th><a href="\(links.thread(tid))" target="_blank">\(title)</a></th>
        <td class="frm"><a href="\(links.board(fid))" class="xg1" target="_blank">\(board)</a></td>
        <td class="by">
        <cite><a href="\(links.space(uid))" target="_blank">\(author)</a></cite>
        <em>\(date)</em>
        </td>
        <td>
        <a href="\(links.thread(tid))" class="xi2" target="_blank">\(value)</a>\(valueEnd)</td>
        </tr>
        """
    }

    private static func boardRow(rank: Int, fid: String, name: String, count: String, links: LinkStyle = .rewritten) -> String {
        """
        <tr>
        <td class="icn" height="36"><span class="\(rankClass(rank))">\(rank)</span></td>
        <th><a href="\(links.board(fid))" target="_blank">\(name)</a></th>
        <td>
        \(count)</td>
        </tr>
        """
    }

    private static func pollItem(
        rank: Int,
        tid: String,
        title: String,
        uid: String,
        author: String,
        avatar: String,
        joins: Int,
        heat: Int,
        date: String,
        links: LinkStyle = .rewritten
    ) -> String {
        """
        <li>
        <div class="t"><span class="\(rankClass(rank))">\(rank)</span></div>
        <div class="cl">
        <div class="u z">
        <a href="\(links.space(uid))" class="avt" target="_blank"><img src="\(avatar)" class="user_avatar"></a>
        <p class="mtn"><a href="\(links.space(uid))" target="_blank">\(author)</a></p>
        </div>
        <div class="s y">
        <a href="\(links.thread(tid))" class="joins" target="_blank">
        <span>\(joins)</span>人参与
        </a>
        <a href="\(links.thread(tid))" class="go" target="_blank">去投票</a>
        </div>
        <div class="c">
        <h4 class="h"><a href="\(links.thread(tid))" target="_blank">\(title)</a></h4>
        <ol><li>选项甲@示例作品甲</li>
        <li>选项乙@示例作品乙</li>
        <li style="list-style-type: none;">...</li>
        </ol>
        <div class="mtn xg1">
        热度 \(heat)<span class="pipe">|</span>
        \(date)</div>
        </div>
        </div>
        </li>
        """
    }

    private static func memberItem(
        rank: Int,
        uid: String,
        name: String,
        color: String,
        avatar: String,
        group: String?,
        stats: String,
        links: LinkStyle = .rewritten
    ) -> String {
        let groupMarkup = group.map { "<font color=\"\(color)\">\($0)</font> " } ?? ""
        return """
        <dl class="bbda cl">
        <dd class="ranknum"><span class="\(rankClass(rank))">\(rank)</span></dd>
        <dd class="m avt"><a href="\(links.space(uid))" target="_blank" c="1"><img src="\(avatar)" class="user_avatar"></a></dd>
        <dt class="y">
        <p class="xw0"><a href="\(links.space(uid))" target="_blank">去串个门</a></p>
        <p class="xw0"><a href="home.php?mod=spacecp&amp;ac=poke&amp;op=send&amp;uid=\(uid)" id="a_poke_\(uid)" onclick="showWindow(this.id, this.href, 'get', 0);" title="打个招呼">打个招呼</a></p>
        <p class="xw0"><a href="home.php?mod=spacecp&amp;ac=pm&amp;op=showmsg&amp;handlekey=showmsg_\(uid)&amp;touid=\(uid)&amp;pmid=0&amp;daterange=2" id="a_sendpm_\(uid)" onclick="showWindow('showMsgBox', this.href, 'get', 0)">发送消息</a></p>
        <p class="xw0"><a href="home.php?mod=spacecp&amp;ac=friend&amp;op=add&amp;uid=\(uid)" id="a_friend_\(uid)" onclick="showWindow('friend_\(uid)', this.href, 'get', 0)" title="加为好友">加为好友</a></p></dt>
        <dt>
        <a href="\(links.space(uid))" target="_blank" style="color:\(color);">\(name)</a>
        </dt>
        <dd>
        <p>
        \(groupMarkup)\(stats)</p>

        </dd>
        </dl>
        """
    }
}
