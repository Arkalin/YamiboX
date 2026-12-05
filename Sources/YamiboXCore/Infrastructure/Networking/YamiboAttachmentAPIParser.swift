import Foundation

public enum YamiboAttachmentDownloadError: LocalizedError, Equatable, Sendable {
    case unsupportedSource
    case invalidAPIResponse
    case linkNotFound
    case invalidImageData

    public var errorDescription: String? {
        switch self {
        case .unsupportedSource: return L10n.string("image.original.unsupported_source")
        case .invalidAPIResponse: return L10n.string("image.original.invalid_api_response")
        case .linkNotFound: return L10n.string("image.original.link_not_found")
        case .invalidImageData: return L10n.string("image.original.invalid_image_data")
        }
    }
}

struct YamiboAttachmentDownloadInfo: Equatable, Sendable {
    var aid: String
    var downloadURL: URL
    var fileName: String?
}

enum YamiboAttachmentAPIParser {
    private static let attachmentDirectory = "/data/attachment/"
    private static let tokenAllowedCharacters = CharacterSet(
        charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
    )

    static func downloadInfo(
        forImageURL imageURL: URL,
        inAPIResponse data: Data,
        baseURL: URL
    ) throws -> YamiboAttachmentDownloadInfo? {
        let posts = try postList(in: data)
        let imagePath = imageURL.path
        guard isAttachmentPath(imagePath) else { return nil }
        for case let post as [String: Any] in posts {
            for case let attachment as [String: Any] in attachments(in: post["attachments"]) {
                if let info = downloadInfo(for: attachment, imagePath: imagePath, baseURL: baseURL) {
                    return info
                }
            }
        }
        return nil
    }

    static func isAttachmentPath(_ path: String) -> Bool {
        path.range(of: attachmentDirectory, options: .caseInsensitive) != nil
    }

    private static func postList(in data: Data) throws -> [Any] {
        guard let object = try? JSONSerialization.jsonObject(with: data),
              let root = object as? [String: Any],
              let variables = root["Variables"] as? [String: Any],
              let posts = variables["postlist"] as? [Any] else {
            throw YamiboAttachmentDownloadError.invalidAPIResponse
        }
        return posts
    }

    private static func attachments(in value: Any?) -> [Any] {
        if let keyed = value as? [String: Any] { return Array(keyed.values) }
        if let listed = value as? [Any] { return listed }
        return []
    }

    private static func downloadInfo(
        for attachment: [String: Any],
        imagePath: String,
        baseURL: URL
    ) -> YamiboAttachmentDownloadInfo? {
        guard let path = string(attachment["attachment"]), !path.isEmpty,
              imagePath.hasSuffix("/" + path),
              let aid = string(attachment["aid"])?.trimmingCharacters(in: .whitespacesAndNewlines), !aid.isEmpty,
              let encodedToken = string(attachment["aidencode"]), !encodedToken.isEmpty else { return nil }
        let rawToken = encodedToken.removingPercentEncoding ?? encodedToken
        guard YamiboAttachmentToken.attachmentID(fromToken: rawToken) == aid,
              let escapedToken = rawToken.addingPercentEncoding(withAllowedCharacters: tokenAllowedCharacters),
              var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else { return nil }
        components.path = "/forum.php"
        components.percentEncodedQuery = "mod=attachment&aid=\(escapedToken)&nothumb=yes"
        guard let downloadURL = components.url else { return nil }
        let fileName = string(attachment["filename"])?.trimmingCharacters(in: .whitespacesAndNewlines)
        return YamiboAttachmentDownloadInfo(
            aid: aid,
            downloadURL: downloadURL,
            fileName: fileName?.isEmpty == false ? fileName : nil
        )
    }

    private static func string(_ value: Any?) -> String? {
        if let text = value as? String { return text }
        if let number = value as? NSNumber { return number.stringValue }
        return nil
    }
}
