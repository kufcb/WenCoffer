//
//  FavoriteArticle.swift
//  WenCoffer
//
//  Created by Codex on 2026/4/3.
//

import Foundation
import SwiftData

@Model
final class FavoriteArticle {
    @Attribute(.unique) var canonicalURL: String
    var originalURL: String
    var title: String
    var source: String
    var summary: String
    var createdAt: Date
    var updatedAt: Date
    var archived: Bool

    init(
        canonicalURL: String,
        originalURL: String,
        title: String,
        source: String,
        summary: String,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        archived: Bool = false
    ) {
        self.canonicalURL = canonicalURL
        self.originalURL = originalURL
        self.title = title
        self.source = source
        self.summary = summary
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.archived = archived
    }

    @Transient
    var url: URL? {
        URL(string: originalURL)
    }

    @Transient
    var hostLabel: String {
        if let host = url?.host?.replacingOccurrences(of: "www.", with: "") {
            return host
        }

        return source
    }

    @Transient
    var relativeUpdatedAtText: String {
        Self.relativeFormatter.localizedString(for: updatedAt, relativeTo: .now)
    }

    private static let relativeFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.unitsStyle = .short
        return formatter
    }()
}
