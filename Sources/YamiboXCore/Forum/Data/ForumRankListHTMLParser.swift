import Foundation

enum ForumRankListHTMLParser {
    private static let statPattern = #"([^\s:：\d][^:：]*?)\s*[:：]\s*(\d+)"#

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
        let entries = (tableEntries(in: document) + pollEntries(in: document) + memberEntries(in: document))
            .filter { seen.insert($0.subject).inserted }

        return ForumRankListPage(
            target: target,
            typeOptions: typeOptions,
            viewOptions: viewOptions,
            filterOptions: periodOptions + orderOptions,
            entries: entries,
            notice: document.firstText(".notice")
        )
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
                details += pipeSeparatedTexts(in: summary)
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

    private static func memberEntries(in document: Document) -> [ForumRankListEntry] {
        document.selectAll(".xld dl").compactMap { item -> ForumRankListEntry? in
            guard let rank = item.firstText(".ranknum .ranks").flatMap(Int.init),
                  let link = item.selectAll("dt").first(where: { !$0.hasClass("y") })?.selectFirst("a[href]"),
                  let uid = link.attrURL("href").flatMap(YamiboForumURLIdentity.userID),
                  let name = link.normalizedText().nilIfBlank else { return nil }
            var details: [String] = []
            let statsElement = item.selectAll("dd p").first
            let group = statsElement?.firstText("font")
            if let group { details.append(group) }
            var stats = statsElement?.normalizedText() ?? ""
            if let group, stats.hasPrefix(group) { stats = String(stats.dropFirst(group.count)).htmlNormalized }
            let pairs = HTMLTextExtractor.matches(pattern: statPattern, in: stats).compactMap { match -> String? in
                guard match.count >= 3 else { return nil }
                return "\(match[1].htmlNormalized): \(match[2])"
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

    private static func pipeSeparatedTexts(in element: Element) -> [String] {
        var parts: [String] = []
        var current = ""
        for node in element.getChildNodes() {
            if let child = node as? Element {
                if child.hasClass("pipe") {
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
