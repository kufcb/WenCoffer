//
//  WebPageReader.swift
//  WenCoffer
//
//  Created by Codex on 2026/4/3.
//

import CoreFoundation
import Foundation
import UIKit
import UIKit

struct WebPageSnapshot: Sendable {
    let canonicalURL: URL
    let title: String
    let source: String
    let summary: String
}

enum WebPageReaderError: LocalizedError {
    case emptyInput
    case invalidURL
    case invalidResponse
    case unreadableContent
    case unsupportedContentType

    var errorDescription: String? {
        switch self {
        case .emptyInput:
            return "请输入想要收藏的网址。"
        case .invalidURL:
            return "这个网址看起来不太完整，请检查后再试。"
        case .invalidResponse:
            return "网页暂时无法访问，稍后再试一次。"
        case .unreadableContent:
            return "网页已经打开，但没有成功读取到可展示的内容。"
        case .unsupportedContentType:
            return "这个链接返回的不是标准网页内容，暂时还不能收藏。"
        }
    }
}

struct WebPageReader: Sendable {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func read(from rawInput: String) async throws -> WebPageSnapshot {
        let inputURL = try normalizedURL(from: rawInput)

        // 微博特殊适配
        if let weiboSnapshot = try await fetchWeiboSnapshot(url: inputURL) {
            return weiboSnapshot
        }

        var request = URLRequest(url: inputURL)
        request.timeoutInterval = 20
        request.setValue("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw WebPageReaderError.invalidResponse
        }

        guard (200 ..< 400).contains(httpResponse.statusCode) else {
            throw WebPageReaderError.invalidResponse
        }

        let mimeType = httpResponse.mimeType?.lowercased() ?? ""
        if !mimeType.isEmpty,
           !mimeType.contains("html"),
           !mimeType.contains("text"),
           !mimeType.contains("xml") {
            throw WebPageReaderError.unsupportedContentType
        }

        guard let html = decodeHTML(from: data, response: httpResponse), !html.isEmpty else {
            throw WebPageReaderError.unreadableContent
        }

        let finalURL = Self.canonicalURL(from: response.url ?? inputURL)
        let parser = HTMLMetadataParser(html: html)

        let title = parser.title?.nonEmptyNormalized
        ?? parser.siteName?.nonEmptyNormalized
        ?? finalURL.host?.strippingWWW
        ?? finalURL.absoluteString

        let source = parser.siteName?.nonEmptyNormalized
        ?? finalURL.host?.strippingWWW
        ?? "未知来源"

        let summary = parser.summary?.nonEmptyNormalized
        ?? parser.firstReadableParagraph?.nonEmptyNormalized
        ?? "暂时没有读取到摘要，点开卡片后可以继续查看网页原文。"

        return WebPageSnapshot(
            canonicalURL: finalURL,
            title: title.normalizedPlainText.truncated(to: 120),
            source: source.normalizedPlainText.replacingOccurrences(of: "@", with: "").truncated(to: 40),
            summary: summary.normalizedPlainText.truncated(to: 180)
        )
    }

    private func fetchWeiboSnapshot(url: URL) async throws -> WebPageSnapshot? {
        let urlString = url.absoluteString

        // 判断是否是微博链接 https://weibo.com/
        guard urlString.hasPrefix("https://weibo.com/") || urlString.hasPrefix("http://weibo.com/") || urlString.hasPrefix("https://m.weibo.cn/") else {
            return nil
        }

        // 提取微博 ID：URL 最后一个 / 后面的内容
        let pathComponents = url.pathComponents
        guard let weiboId = pathComponents.last, !weiboId.isEmpty, weiboId != "/" else {
            return nil
        }

        // 构建微博 API URL
        let apiURLString = "https://weibo.com/ajax/statuses/show?id=\(weiboId)&locale=zh-CN&isGetLongText=true"
        guard let apiURL = URL(string: apiURLString) else {
            return nil
        }

        var request = URLRequest(url: apiURL)
        request.timeoutInterval = 20
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("https://weibo.com", forHTTPHeaderField: "Referer")

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200 ..< 400).contains(httpResponse.statusCode) else {
            return nil
        }

        // 解析 JSON 响应
        struct WeiboResponse: Codable {
            let textRaw: String?
            let user: WeiboUser?

            enum CodingKeys: String, CodingKey {
                case textRaw = "text_raw"
                case user
            }
        }

        struct WeiboUser: Codable {
            let screenName: String?

            enum CodingKeys: String, CodingKey {
                case screenName = "screen_name"
            }
        }

        let decoder = JSONDecoder()
        let weiboData = try decoder.decode(WeiboResponse.self, from: data)

        print("抓取微博网页:"+apiURLString)
        print(weiboData)
        let title = weiboData.user?.screenName?.nonEmptyNormalized
            ?? "微博"
        let summary = weiboData.textRaw?.nonEmptyNormalized
            ?? "暂时没有读取到摘要，点开卡片后可以继续查看网页原文。"

        return WebPageSnapshot(
            canonicalURL: url,
            title: title.normalizedPlainText.truncated(to: 120),
            source: "微博",
            summary: summary.normalizedPlainText.truncated(to: 180)
        )
    }

    private func normalizedURL(from rawInput: String) throws -> URL {
        let trimmed = rawInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw WebPageReaderError.emptyInput
        }

        let candidate = trimmed.contains("://") ? trimmed : "https://\(trimmed)"

        guard
            let url = URL(string: candidate),
            let scheme = url.scheme?.lowercased(),
            ["http", "https"].contains(scheme),
            url.host != nil
        else {
            throw WebPageReaderError.invalidURL
        }

        return Self.canonicalURL(from: url)
    }

    private func decodeHTML(from data: Data, response: HTTPURLResponse) -> String? {
        if
            let encodingName = response.textEncodingName,
            let encoding = String.Encoding(ianaCharsetName: encodingName),
            let html = String(data: data, encoding: encoding),
            !html.isEmpty
        {
            return html
        }

        let fallbackEncodings: [String.Encoding] = [
            .utf8,
            .unicode,
            .utf16LittleEndian,
            .utf16BigEndian,
            .isoLatin1,
            .windowsCP1252
        ]

        for encoding in fallbackEncodings {
            if let html = String(data: data, encoding: encoding), !html.isEmpty {
                return html
            }
        }

        return String(decoding: data, as: UTF8.self)
    }

    private static func canonicalURL(from url: URL) -> URL {
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return url
        }

        components.scheme = components.scheme?.lowercased()
        components.host = components.host?.lowercased()
        components.fragment = nil

        if components.scheme == "https", components.port == 443 {
            components.port = nil
        }

        if components.scheme == "http", components.port == 80 {
            components.port = nil
        }

        return components.url ?? url
    }
}

private struct HTMLMetadataParser {
    let html: String
    let metaTags: [[String: String]]

    init(html: String) {
        self.html = html
        self.metaTags = Self.parseMetaTags(in: html)
    }

    var title: String? {
        metaContent(for: ["og:title", "twitter:title"])
        ?? Self.firstMatch(in: html, pattern: #"<title[^>]*>(.*?)</title>"#)
    }

    var siteName: String? {
        metaContent(for: ["og:site_name", "application-name", "twitter:site"])
    }

    var summary: String? {
        metaContent(for: ["og:description", "description", "twitter:description"])
    }

    var firstReadableParagraph: String? {
        let paragraphPattern = #"<p\b[^>]*>(.*?)</p>"#
        let matches = Self.matches(in: html, pattern: paragraphPattern)

        for match in matches {
            let plainText = Self.htmlToPlainText(match)
            if plainText.count >= 36 {
                return plainText
            }
        }

        return Self.htmlToPlainText(html).truncated(to: 180)
    }

    private func metaContent(for keys: [String]) -> String? {
        for key in keys {
            if let value = metaTags.first(where: { tag in
                tag["property"]?.caseInsensitiveCompare(key) == .orderedSame
                || tag["name"]?.caseInsensitiveCompare(key) == .orderedSame
            })?["content"], !value.normalizedPlainText.isEmpty {
                return value
            }
        }

        return nil
    }

    private static func parseMetaTags(in html: String) -> [[String: String]] {
        let pattern = #"<meta\b[^>]*>"#
        return matches(in: html, pattern: pattern).map(parseAttributes(from:))
    }

    private static func parseAttributes(from tag: String) -> [String: String] {
        let pattern = #"([A-Za-z_:][-A-Za-z0-9_:.]*)\s*=\s*(['"])(.*?)\2"#
        let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
        let nsRange = NSRange(tag.startIndex ..< tag.endIndex, in: tag)

        var attributes: [String: String] = [:]

        regex?.enumerateMatches(in: tag, options: [], range: nsRange) { result, _, _ in
            guard
                let result,
                let nameRange = Range(result.range(at: 1), in: tag),
                let valueRange = Range(result.range(at: 3), in: tag)
            else {
                return
            }

            attributes[String(tag[nameRange]).lowercased()] = String(tag[valueRange])
        }

        return attributes
    }

    private static func firstMatch(in source: String, pattern: String) -> String? {
        matches(in: source, pattern: pattern).first
    }

    private static func matches(in source: String, pattern: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]) else {
            return []
        }

        let nsRange = NSRange(source.startIndex ..< source.endIndex, in: source)

        return regex.matches(in: source, options: [], range: nsRange).compactMap { result in
            let preferredRange = result.numberOfRanges > 1 ? result.range(at: 1) : result.range(at: 0)
            guard let range = Range(preferredRange, in: source) else {
                return nil
            }

            return String(source[range])
        }
    }

    private static func htmlToPlainText(_ source: String) -> String {
        let cleanedHTML = source
            .replacingOccurrences(of: #"<script\b[^>]*>.*?</script>"#, with: "", options: .regularExpression)
            .replacingOccurrences(of: #"<style\b[^>]*>.*?</style>"#, with: "", options: .regularExpression)
            .replacingOccurrences(of: #"<noscript\b[^>]*>.*?</noscript>"#, with: "", options: .regularExpression)

        let htmlData = Data(cleanedHTML.utf8)
        if let attributed = try? NSAttributedString(
            data: htmlData,
            options: [
                .documentType: NSAttributedString.DocumentType.html,
                .characterEncoding: String.Encoding.utf8.rawValue
            ],
            documentAttributes: nil
        ) {
            return attributed.string.normalizedPlainText
        }

        return cleanedHTML
            .replacingOccurrences(of: #"<[^>]+>"#, with: " ", options: .regularExpression)
            .normalizedPlainText
    }
}

private extension String {
    var normalizedPlainText: String {
        replacingOccurrences(of: #"[\s\u{00A0}]+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var strippingWWW: String {
        hasPrefix("www.") ? String(dropFirst(4)) : self
    }

    var nonEmptyNormalized: String? {
        let normalized = normalizedPlainText
        return normalized.isEmpty ? nil : normalized
    }

    func truncated(to maxLength: Int) -> String {
        guard count > maxLength else {
            return self
        }

        let endIndex = index(startIndex, offsetBy: maxLength)
        return String(self[..<endIndex]).trimmingCharacters(in: .whitespacesAndNewlines) + "…"
    }
}

private extension String.Encoding {
    init?(ianaCharsetName: String) {
        let cfEncoding = CFStringConvertIANACharSetNameToEncoding(ianaCharsetName as CFString)
        guard cfEncoding != kCFStringEncodingInvalidId else {
            return nil
        }

        let nsEncoding = CFStringConvertEncodingToNSStringEncoding(cfEncoding)
        self.init(rawValue: nsEncoding)
    }
}
