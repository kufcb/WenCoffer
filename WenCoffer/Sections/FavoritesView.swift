//
//  FavoritesView.swift
//  WenCoffer
//
//  Created by Codex on 2026/4/3.
//

import SwiftUI
import SwiftData

struct FavoritesView: View {
    @Query(filter: #Predicate<FavoriteArticle> { !$0.archived }, sort: \FavoriteArticle.updatedAt, order: .reverse) private var favorites: [FavoriteArticle]
    @State private var selectedFavorite: FavoriteArticle?
    @Environment(\.modelContext) private var modelContext
    @State private var favoriteToDelete: FavoriteArticle?
    @State private var showDeleteConfirmation = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            if favorites.isEmpty {
                emptyState
            } else {
                contentState
            }
        }
        .fullScreenCover(item: $selectedFavorite) { favorite in
            FavoriteDetailView(favorite: favorite)
        }
        .alert("确认删除", isPresented: $showDeleteConfirmation, presenting: favoriteToDelete) { favorite in
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                deleteFavorite(favorite)
            }
        } message: { favorite in
            Text("确定要删除「\(favorite.title)」吗？")
        }
    }

    private var emptyState: some View {
        VStack(spacing: 24) {
            EmptyBoxArtwork()
                .frame(width: 230, height: 230)

            VStack(spacing: 10) {
                Text("暂无收藏内容")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(Color(red: 0.48, green: 0.49, blue: 0.51))

                Text("点一下底部加号添加收藏。")
                    .font(.system(size: 15, weight: .medium))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color(red: 0.69, green: 0.69, blue: 0.71))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 72)
        .padding(.horizontal, 18)
        .padding(.bottom, 140)
    }

    private var contentState: some View {
        VStack(alignment: .leading, spacing: 18) {
            FavoriteShelfSummaryCard(totalCount: favorites.count, latestSource: favorites.first?.source)
                .padding(.top, 8)

            Text("最近收藏")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color(red: 0.22, green: 0.22, blue: 0.23))
                .padding(.horizontal, 18)

            LazyVStack(spacing: 14) {
                ForEach(favorites) { favorite in
                    Button {
                        selectedFavorite = favorite
                    } label: {
                        FavoriteArticleCard(favorite: favorite)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button {
                            archiveFavorite(favorite)
                        } label: {
                            Label("归档", systemImage: "archivebox")
                        }
                        
                        Button(role: .destructive) {
                            favoriteToDelete = favorite
                            showDeleteConfirmation = true
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
        }
        .padding(.bottom, 140)
    }

    private func deleteFavorite(_ favorite: FavoriteArticle) {
        modelContext.delete(favorite)
        try? modelContext.save()
    }
    
    private func archiveFavorite(_ favorite: FavoriteArticle) {
        favorite.archived = true
        favorite.updatedAt = .now
        try? modelContext.save()
    }
}

private struct FavoriteShelfSummaryCard: View {
    let totalCount: Int
    let latestSource: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("网页收藏")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color(red: 0.38, green: 0.39, blue: 0.43))

            HStack(alignment: .bottom, spacing: 10) {
                Text("\(totalCount)")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(red: 0.17, green: 0.19, blue: 0.22))

                Text("篇")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color(red: 0.43, green: 0.46, blue: 0.5))

                Spacer()

                if let latestSource {
                    Label(latestSource, systemImage: "network")
                        .font(.system(size: 13, weight: .semibold))
                        .lineLimit(1)
                        .foregroundStyle(Color(red: 0.18, green: 0.45, blue: 0.73))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            Capsule(style: .continuous)
                                .fill(Color.white.opacity(0.5))
                        )
                }
            }

            Text("输入网址后，会自动抓取网页信息，点开卡片就能阅读原文。")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Color(red: 0.43, green: 0.45, blue: 0.48))
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.90, green: 0.95, blue: 1.0),
                            Color(red: 0.95, green: 0.98, blue: 0.98)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Color.white.opacity(0.78), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.05), radius: 16, x: 0, y: 10)
        )
        .padding(.horizontal, 18)
    }
}

struct FavoritesView_Previews: PreviewProvider {
    static var previews: some View {
        FavoritesView()
            .modelContainer(for: FavoriteArticle.self, inMemory: true)
    }
}
