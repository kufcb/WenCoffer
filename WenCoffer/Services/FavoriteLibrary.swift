//
//  FavoriteLibrary.swift
//  WenCoffer
//
//  Created by Codex on 2026/4/3.
//

import Foundation
import SwiftData

@MainActor
struct FavoriteLibrary {
    private let reader: WebPageReader

    init(reader: WebPageReader? = nil) {
        self.reader = reader ?? WebPageReader()
    }

    func saveFavorite(from rawInput: String, in context: ModelContext) async throws -> FavoriteArticle {
        let snapshot = try await reader.read(from: rawInput)
        let canonicalURL = snapshot.canonicalURL.absoluteString

        let descriptor = FetchDescriptor<FavoriteArticle>(
            predicate: #Predicate { article in
                article.canonicalURL == canonicalURL
            }
        )

        let favorite = try context.fetch(descriptor).first
        ?? FavoriteArticle(
            canonicalURL: canonicalURL,
            originalURL: canonicalURL,
            title: snapshot.title,
            source: snapshot.source,
            summary: snapshot.summary
        )

        if favorite.modelContext == nil {
            context.insert(favorite)
        }

        favorite.canonicalURL = canonicalURL
        favorite.originalURL = snapshot.canonicalURL.absoluteString
        favorite.title = snapshot.title
        favorite.source = snapshot.source
        favorite.summary = snapshot.summary
        favorite.updatedAt = .now

        try context.save()
        return favorite
    }
}
