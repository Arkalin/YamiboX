import Foundation

enum ForumRankListHTMLParser {
    private static let statPattern = #"([^\s:：\d][^:：]*?)\s*[:：]\s*(\d+)(?:\s*([^\d\s:：]+)(?=\s*$))?"#

    static func parse(_ html: String, target: ForumRankListTarget) throws -> ForumRankListPage {
        try YamiboHTMLPageInspector.ensureReadable(html)
        let document = try KannaSoup.parse(html, baseURL: YamiboDomain.baseURL.absoluteString)
        guard document.selectAll(".tbn a[href]").contains(where: { $0.attr("href").contains("mod=ranklist") }) else {
            throw YamiboError.parsingFailed(context: L10n.string("forum.ranklist.title"))
        }
        let typeOptions = options(document.selectAll(".tbn li a[href]")) { $0.parent()?.hasClass("a") == true }
        let viewOptions = options(document.selectAll("ul.tb li a[href]")) { $0.parent()?.hasClass("a") == true }
        let periodOptions = options(document.selectAll("#before a[href]")) { $0.hasClass("a") }
        let orderOptions = options(document.selectAll("#orderby a[href]")) { $0.hasClass("a") }

        var seen = Set<ForumRankListSubject>()
        let entries = (tableEntries(in: document) + pollEntries(in: document)
            + activityEntries(in: document) + memberEntries(in: document))
            .filter { seen.insert($0.subject).inserted }
        guard !entries.isEmpty || isEmptyRankList(document) else {
            throw YamiboError.parsingFailed(context: L10n.string("forum.ranklist.title"))
        }

        return ForumRankListPage(
            target: target,
            typeOptions: typeOptions,
            viewOptions: viewOptions,
            filterOptions: periodOptions + orderOptions,
            entries: entries,
            notice: document.firstText(".notice")
        )
    }

    private static func isEmptyRankList(_ document: Document) -> Bool {
        guard document.selectFirst(".ranks") == nil else { return false }
        return document.selectFirst(".emp, .tl table, ul.el.pll, table.acl, .xld") != nil
    }

    private static func options(_ links: [Element], isSelected: (Element) -> Bool) -> [ForumRankListOption] {
        var seen = Set<ForumRankListTarget>()
        return links.compactMap { link in
            guard let url = link.attrURL("href"),
                  url.queryItemValue("type") != nil,
                  let target = ForumRankListTarget(url: url),
                  let title = optionTitle(of: link),
                  seen.insert(target).inserted else { return nil }
            return ForumRankListOption(title: title, target: target, isSelected: isSelected(link))
        }
    }

    private static func optionTitle(of link: Element) -> String? {
        if let title = link.normalizedText().nilIfBlank { return title }
        guard let siblings = link.parent()?.getChildNodes(),
              let index = siblings.firstIndex(where: { ($0 as? Element)?.isSameDOMNode(as: link) == true }) else { return nil }
        for node in siblings.dropFirst(index + 1) {
            if node is Element { return nil }
            if let title = node.text().htmlNormalized.nilIfBlank { return title }
        }
        return nil
    }

    private static func tableEntries(in document: Document) -> [ForumRankListEntry] {
        guard let table = document.selectFirst(".tl table") else { return [] }
        let rows = table.selectAll("tr")
        let header = rows.first { $0.selectFirst(".ranks") == nil }
            .flatMap { $0.selectAll("td").last?.normalizedText().nilIfBlank }
        return rows.compactMap { row -> ForumRankListEntry? in
            guard let rank = row.firstText("td.icn .ranks").flatMap(Int.init),
                  let link = row.selectFirst("th a[href]"),
                  let url = link.attrURL("href"),
                  let title = link.normalizedText().nilIfBlank else { return nil }
            let metric = row.selectAll("td").last?.normalizedText().nilIfBlank.flatMap(Int.init).map { value in
                ForumRankListMetric(label: header ?? "", value: value)
            }
            if let tid = YamiboForumURLIdentity.threadID(from: url.absoluteString) {
                let authorLink = row.selectFirst("td.by cite a[href]")
                let boardLink = row.selectFirst("td.frm a[href]")
                return ForumRankListEntry(
                    rank: rank,
                    subject: .thread(tid: tid),
                    title: title,
                    authorName: authorLink?.normalizedText().nilIfBlank,
                    authorID: authorLink?.attrURL("href").flatMap(YamiboForumURLIdentity.userID),
                    boardID: boardLink?.attrURL("href").flatMap(YamiboForumURLIdentity.forumID),
                    boardName: boardLink?.normalizedText().nilIfBlank,
                    metric: metric,
                    details: row.firstText("td.by em").map { [$0] } ?? []
                )
            }
            guard let fid = YamiboForumURLIdentity.forumID(from: url) else { return nil }
            return ForumRankListEntry(rank: rank, subject: .board(fid: fid), title: title, metric: metric)
        }
    }

    private static func pollEntries(in document: Document) -> [ForumRankListEntry] {
        document.selectAll("ul.el.pll > li").compactMap { item -> ForumRankListEntry? in
            guard let rank = item.firstText(".t .ranks").flatMap(Int.init),
                  let link = item.selectFirst(".c h4 a[href]"),
                  let url = link.attrURL("href"),
                  let tid = YamiboForumURLIdentity.threadID(from: url.absoluteString),
                  let title = link.normalizedText().nilIfBlank else { return nil }
            let authorLink = item.selectFirst(".u p a[href]")
            var details: [String] = []
            if let joins = item.selectFirst(".s .joins")?.normalizedText().filter({ !$0.isWhitespace }).nilIfBlank {
                details.append(joins)
            }
            if let summary = item.selectFirst(".c .xg1") {
                details += separatedTexts(in: summary, isSeparator: isPipe)
            }
            return ForumRankListEntry(
                rank: rank,
                subject: .thread(tid: tid),
                title: title,
                authorName: authorLink?.normalizedText().nilIfBlank,
                authorID: authorLink?.attrURL("href").flatMap(YamiboForumURLIdentity.userID),
                avatarURL: item.selectFirst(".u img")?.attrURL("src"),
                details: details
            )
        }
    }

    private static func activityEntries(in document: Document) -> [ForumRankListEntry] {
        document.selectAll("table.acl tr").compactMap { row -> ForumRankListEntry? in
            guard let rank = row.firstText(".ranks").flatMap(Int.init),
                  let link = row.selectFirst("h4 a[href]"),
                  let url = link.attrURL("href"),
                  let tid = YamiboForumURLIdentity.threadID(from: url.absoluteString),
                  let title = link.normalizedText().nilIfBlank else { return nil }
            let authorLink = row.selectFirst("td.orgr p a[href]")
            var details: [String] = []
            if let address = row.selectFirst("td.addr") {
                details += separatedTexts(in: address, isSeparator: isLineBreak)
            }
            if let schedule = row.selectFirst("p.mbn") {
                details += scheduleTexts(in: schedule)
            }
            return ForumRankListEntry(
                rank: rank,
                subject: .thread(tid: tid),
                title: title,
                authorName: authorLink?.normalizedText().nilIfBlank,
                authorID: authorLink?.attrURL("href").flatMap(YamiboForumURLIdentity.userID),
                avatarURL: row.selectFirst("td.orgr .avt img")?.attrURL("src"),
                metric: row.firstText("p.xg1").flatMap(labeledMetric(from:)),
                details: details
            )
        }
    }

    private static func scheduleTexts(in schedule: Element) -> [String] {
        let status = schedule.firstText(".xg1")
        var time = schedule.normalizedText()
        if let status, time.hasSuffix(status) {
            time = String(time.dropLast(status.count))
        }
        if let colon = time.firstIndex(where: { $0 == ":" || $0 == "：" }),
           !time[..<colon].contains(where: \.isNumber) {
            time = String(time[time.index(after: colon)...])
        }
        return [status, time.htmlNormalized.nilIfBlank].compactMap { $0 }
    }

    private static func labeledMetric(from text: String) -> ForumRankListMetric? {
        guard let match = HTMLTextExtractor.firstMatch(pattern: #"^(\D*?)\s*(\d+)$"#, in: text),
              match.count >= 3,
              let value = Int(match[2]) else { return nil }
        return ForumRankListMetric(label: match[1].htmlNormalized, value: value)
    }

    private static func isPipe(_ element: Element) -> Bool {
        element.hasClass("pipe")
    }

    private static func isLineBreak(_ element: Element) -> Bool {
        element.tagName().lowercased() == "br"
    }

    private static func memberEntries(in document: Document) -> [ForumRankListEntry] {
        document.selectAll(".xld dl").compactMap { item -> ForumRankListEntry? in
            guard let rank = item.firstText(".ranknum .ranks").flatMap(Int.init),
                  let link = item.selectAll("dt").first(where: { !$0.hasClass("y") })?.selectFirst("a[href]"),
                  let uid = link.attrURL("href").flatMap(YamiboForumURLIdentity.userID),
                  let name = link.normalizedText().nilIfBlank else { return nil }
            var details: [String] = []
            let paragraphs = item.selectAll("dd p")
            let group = paragraphs.compactMap { $0.firstText("font") }.first
            if let group { details.append(group) }
            var stats = paragraphs.map { $0.normalizedText() }.joined(separator: " ").htmlNormalized
            if let group, stats.hasPrefix(group) { stats = String(stats.dropFirst(group.count)).htmlNormalized }
            let pairs = HTMLTextExtractor.matches(pattern: statPattern, in: stats).compactMap { match -> String? in
                guard match.count >= 3 else { return nil }
                let unit = match.count >= 4 ? " \(match[3])" : ""
                return "\(match[1].htmlNormalized): \(match[2])\(unit)"
            }
            if !pairs.isEmpty {
                details += pairs
            } else if let stats = stats.nilIfBlank {
                details.append(stats)
            }
            return ForumRankListEntry(
                rank: rank,
                subject: .member(uid: uid),
                title: name,
                avatarURL: item.selectFirst(".avt img")?.attrURL("src"),
                details: details
            )
        }
    }

    private static func separatedTexts(in element: Element, isSeparator: (Element) -> Bool) -> [String] {
        var parts: [String] = []
        var current = ""
        for node in element.getChildNodes() {
            if let child = node as? Element {
                if isSeparator(child) {
                    parts.append(current)
                    current = ""
                } else {
                    current += " " + child.text()
                }
            } else {
                current += node.text()
            }
        }
        parts.append(current)
        return parts.map(\.htmlNormalized).filter { !$0.isEmpty }
    }
}
