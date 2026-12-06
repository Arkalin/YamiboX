import Foundation

enum YamiboAttachmentToken {
    static func attachmentID(fromToken token: String) -> String? {
        let decoded = (token.removingPercentEncoding ?? token).trimmingCharacters(in: .whitespacesAndNewlines)
        var base64 = decoded
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        while base64.hasSuffix("=") { base64.removeLast() }
        let remainder = base64.utf8.count % 4
        guard !base64.isEmpty, remainder != 1 else { return nil }
        if remainder > 0 { base64 += String(repeating: "=", count: 4 - remainder) }
        guard let data = Data(base64Encoded: base64),
              let text = String(data: data, encoding: .utf8),
              let first = text.split(separator: "|", omittingEmptySubsequences: false).first,
              !first.isEmpty,
              first.utf8.allSatisfy({ (48...57).contains($0) }) else { return nil }
        return String(first)
    }
}
