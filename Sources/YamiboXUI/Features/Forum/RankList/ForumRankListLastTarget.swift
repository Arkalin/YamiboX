import Foundation
import YamiboXCore

enum ForumRankListLastTarget {
    static func current(in defaults: UserDefaults = .standard) -> ForumRankListTarget {
        guard let query = defaults.string(forKey: YamiboAppStorageKey.forumRankListLastTarget),
              let url = URL(string: "misc.php?\(query)"),
              let target = ForumRankListTarget(url: url) else {
            return .landing
        }
        return target
    }

    static func set(_ target: ForumRankListTarget, in defaults: UserDefaults = .standard) {
        guard let query = target.url.query else { return }
        defaults.set(query, forKey: YamiboAppStorageKey.forumRankListLastTarget)
    }
}
