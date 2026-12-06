import Foundation
import ImageIO

public struct YamiboOriginalImage: Equatable, Sendable {
    public var data: Data
    public var fileName: String?

    public init(data: Data, fileName: String?) {
        self.data = data
        self.fileName = fileName
    }
}

public struct YamiboAttachmentOriginalImageLoader: Sendable {
    public typealias APIFetcher = @Sendable (URL) async throws -> Data

    private let imageLoader: any YamiboImageDataLoading
    private let fetchAPI: APIFetcher

    public init(imageLoader: any YamiboImageDataLoading, fetchAPI: @escaping APIFetcher) {
        self.imageLoader = imageLoader
        self.fetchAPI = fetchAPI
    }

    public static func canDownloadOriginal(for source: YamiboImageSource) -> Bool {
        guard source.purpose == .content,
              YamiboDomain.isForumURL(source.url),
              YamiboAttachmentAPIParser.isAttachmentPath(source.url.path),
              let referer = source.refererPageURL else { return false }
        return apiURL(forRefererPage: referer) != nil
    }

    static func apiURL(forRefererPage url: URL) -> URL? {
        guard YamiboDomain.isForumURL(url),
              let threadID = YamiboThreadURLCanonicalizer.threadID(from: url),
              var components = URLComponents(url: YamiboDomain.baseURL, resolvingAgainstBaseURL: false) else { return nil }
        let refererItems = URLComponents(url: url, resolvingAgainstBaseURL: true)?.queryItems ?? []
        let queryValue: (String) -> String? = { name in
            guard let trimmed = refererItems.first(where: { $0.name == name })?.value?
                .trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
            return trimmed
        }
        let page = positivePage(queryValue("page")) ?? positivePage(rewrittenPage(in: url)) ?? 1
        var items: [URLQueryItem] = [
            URLQueryItem(name: "version", value: "1"),
            URLQueryItem(name: "module", value: "viewthread"),
            URLQueryItem(name: "tid", value: threadID),
            URLQueryItem(name: "page", value: String(page))
        ]
        if let authorID = queryValue("authorid") { items.append(URLQueryItem(name: "authorid", value: authorID)) }
        if let orderType = queryValue("ordertype") { items.append(URLQueryItem(name: "ordertype", value: orderType)) }
        components.user = nil
        components.password = nil
        components.fragment = nil
        components.path = "/api/mobile/index.php"
        components.queryItems = items
        return components.url
    }

    func downloadInfo(for source: YamiboImageSource) async throws -> YamiboAttachmentDownloadInfo {
        guard Self.canDownloadOriginal(for: source),
              let referer = source.refererPageURL,
              let apiURL = Self.apiURL(forRefererPage: referer) else {
            throw YamiboAttachmentDownloadError.unsupportedSource
        }
        let response = try await fetchAPI(apiURL)
        guard let info = try YamiboAttachmentAPIParser.downloadInfo(
            forImageURL: source.url,
            inAPIResponse: response,
            baseURL: YamiboDomain.baseURL
        ) else {
            throw YamiboAttachmentDownloadError.linkNotFound
        }
        return info
    }

    public func originalImage(for source: YamiboImageSource) async throws -> YamiboOriginalImage {
        let info = try await downloadInfo(for: source)
        let data = try await imageLoader.data(for: YamiboImageSource(url: info.downloadURL, refererPageURL: source.refererPageURL))
        guard Self.isImageData(data) else { throw YamiboAttachmentDownloadError.invalidImageData }
        return YamiboOriginalImage(data: data, fileName: info.fileName)
    }

    private static func positivePage(_ value: String?) -> Int? {
        guard let value, value.utf8.allSatisfy({ (48...57).contains($0) }),
              let page = Int(value), page > 0 else { return nil }
        return page
    }

    private static func rewrittenPage(in url: URL) -> String? {
        HTMLTextExtractor.firstMatch(pattern: #"thread-\d+-(\d+)-\d+\.html"#, in: url.path)?
            .dropFirst()
            .first
    }

    private static func isImageData(_ data: Data) -> Bool {
        guard !data.isEmpty,
              let source = CGImageSourceCreateWithData(data as CFData, [kCGImageSourceShouldCache: false] as CFDictionary) else {
            return false
        }
        return CGImageSourceGetCount(source) > 0
    }
}
