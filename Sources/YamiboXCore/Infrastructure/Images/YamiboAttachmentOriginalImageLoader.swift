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
    private let imageLoader: any YamiboImageDataLoading
    private let makeClient: @Sendable () async -> YamiboClient

    init(imageLoader: any YamiboImageDataLoading, makeClient: @escaping @Sendable () async -> YamiboClient) {
        self.imageLoader = imageLoader
        self.makeClient = makeClient
    }

    public static func canDownloadOriginal(for source: YamiboImageSource) -> Bool {
        attachmentRoute(for: source) != nil
    }

    private static func attachmentRoute(for source: YamiboImageSource) -> YamiboRoute? {
        guard source.purpose == .content,
              YamiboDomain.isForumURL(source.url),
              YamiboAttachmentAPIParser.isAttachmentPath(source.url.path),
              let url = source.refererPageURL, YamiboDomain.isForumURL(url),
              let threadID = YamiboThreadURLCanonicalizer.threadID(from: url) else { return nil }
        let refererItems = URLComponents(url: url, resolvingAgainstBaseURL: true)?.queryItems ?? []
        let queryValue: (String) -> String? = { name in
            guard let trimmed = refererItems.first(where: { $0.name == name })?.value?
                .trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
            return trimmed
        }
        guard queryValue("goto")?.lowercased() != "findpost", queryValue("mod")?.lowercased() != "redirect" else { return nil }
        let page = positivePage(queryValue("page")) ?? positivePage(rewrittenPage(in: url)) ?? 1
        return .threadAttachments(tid: threadID, page: page, authorID: queryValue("authorid"), orderType: queryValue("ordertype"))
    }

    public func originalImage(for source: YamiboImageSource) async throws -> YamiboOriginalImage {
        guard let route = Self.attachmentRoute(for: source) else {
            throw YamiboAttachmentDownloadError.unsupportedSource
        }
        let client = await makeClient()
        do {
            return try await download(source, route: route, client: client)
        } catch {
            if LoadDiagnosticError.classificationError(error) as? ForumWAFFailure == .sessionInvalidated {
                throw CancellationError()
            }
            throw error
        }
    }

    private func download(_ source: YamiboImageSource, route: YamiboRoute, client: YamiboClient) async throws -> YamiboOriginalImage {
        let response = try await client.fetchMobileAPIData(for: route)
        guard let info = try YamiboAttachmentAPIParser.downloadInfo(
            forImageURL: source.url,
            inAPIResponse: response,
            baseURL: YamiboDomain.baseURL
        ) else {
            throw YamiboAttachmentDownloadError.linkNotFound
        }
        let original = YamiboImageSource(url: info.downloadURL, refererPageURL: source.refererPageURL)
        let context = try await imageLoader.loadContext(for: original)
        guard context.accountGeneration == client.requestContext.key.generation else { throw CancellationError() }
        let data = try await imageLoader.data(for: original, context: context)
        guard Self.isImageData(data) else { throw YamiboAttachmentDownloadError.invalidImageData }
        try await client.requestContext.validate()
        try Task.checkCancellation()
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
