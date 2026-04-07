//
//  FavoriteDetailView.swift
//  WenCoffer
//
//  Created by Codex on 2026/4/3.
//

import SwiftUI

struct FavoriteDetailView: View {
    let favorite: FavoriteArticle

    @Environment(\.dismiss) private var dismiss

    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if let url = favorite.url {
                    ZStack {
                        WebPageView(url: url, isLoading: $isLoading, errorMessage: $errorMessage)
                            .ignoresSafeArea(edges: .bottom)

                        if isLoading {
                            ProgressView("正在加载网页")
                                .font(.system(size: 15, weight: .semibold))
                                .padding(.horizontal, 18)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .fill(Color.white.opacity(0.92))
                                        .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 8)
                                )
                        }

                        if let errorMessage {
                            errorOverlay(message: errorMessage)
                        }
                    }
                    .background(Color(red: 0.97, green: 0.97, blue: 0.96))
                } else {
                    errorOverlay(message: "这个网页地址已经失效了，暂时无法打开。")
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Color(red: 0.22, green: 0.23, blue: 0.26))
                    }
                }

                ToolbarItem(placement: .principal) {
                    VStack(spacing: 3) {
                        Text(favorite.title)
                            .font(.system(size: 15, weight: .semibold))
                            .lineLimit(1)
                            .foregroundStyle(Color(red: 0.18, green: 0.19, blue: 0.22))

                        Text(favorite.source)
                            .font(.system(size: 12, weight: .medium))
                            .lineLimit(1)
                            .foregroundStyle(Color(red: 0.5, green: 0.52, blue: 0.55))
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    if let url = favorite.url {
                        Link(destination: url) {
                            Image(systemName: "safari")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Color(red: 0.19, green: 0.34, blue: 0.74))
                        }
                    }
                }
            }
        }
    }

    private func errorOverlay(message: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(Color(red: 0.82, green: 0.39, blue: 0.32))

            Text(message)
                .font(.system(size: 14, weight: .medium))
                .multilineTextAlignment(.center)
                .foregroundStyle(Color(red: 0.39, green: 0.41, blue: 0.45))
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.white.opacity(0.94))
                .shadow(color: Color.black.opacity(0.06), radius: 14, x: 0, y: 10)
        )
        .padding(.horizontal, 28)
    }
}
