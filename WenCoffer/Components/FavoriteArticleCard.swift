//
//  FavoriteArticleCard.swift
//  WenCoffer
//
//  Created by Codex on 2026/4/4.
//

import SwiftUI

struct FavoriteArticleCard: View {
    let favorite: FavoriteArticle

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(favorite.title)
                        .font(.system(size: 19, weight: .bold))
                        .lineLimit(2)
                        .foregroundStyle(Color(red: 0.18, green: 0.19, blue: 0.21))

                    HStack(spacing: 8) {
                        Text(favorite.source)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color(red: 0.19, green: 0.49, blue: 0.81))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(Color(red: 0.91, green: 0.96, blue: 1.0))
                            )

                        Text(favorite.relativeUpdatedAtText)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Color(red: 0.54, green: 0.56, blue: 0.6))
                    }
                }

                Spacer(minLength: 0)

                Image(systemName: "arrow.up.forward.square")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color(red: 0.63, green: 0.66, blue: 0.72))
            }

            Text(favorite.summary)
                .font(.system(size: 15, weight: .medium))
                .lineSpacing(3)
                .lineLimit(3)
                .foregroundStyle(Color(red: 0.42, green: 0.44, blue: 0.47))

            Text(favorite.hostLabel)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color(red: 0.61, green: 0.63, blue: 0.67))
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color.white.opacity(0.84))
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(Color.white.opacity(0.8), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.05), radius: 14, x: 0, y: 10)
        )
    }
}
