//
//  ArchivedFavoritesView.swift
//  WenCoffer
//
//  Created by Codex on 2026/4/4.
//

import SwiftUI
import SwiftData

struct ArchivedFavoritesView: View {
    @Query(filter: #Predicate<FavoriteArticle> { $0.archived }, sort: \FavoriteArticle.updatedAt, order: .reverse) private var archivedFavorites: [FavoriteArticle]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var selectedFavorite: FavoriteArticle?
    @State private var favoriteToDelete: FavoriteArticle?
    @State private var showDeleteConfirmation = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                if archivedFavorites.isEmpty {
                    emptyState
                } else {
                    contentState
                }
            }
            .navigationTitle("归档收藏")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("关闭") {
                        dismiss()
                    }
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
    }

    private var emptyState: some View {
        VStack(spacing: 24) {
            Image(systemName: "archivebox")
                .font(.system(size: 80))
                .foregroundStyle(Color(red: 0.69, green: 0.69, blue: 0.71))

            VStack(spacing: 10) {
                Text("暂无归档内容")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(Color(red: 0.48, green: 0.49, blue: 0.51))

                Text("长按收藏可以归档到这里。")
                    .font(.system(size: 15, weight: .medium))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color(red: 0.69, green: 0.69, blue: 0.71))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 120)
        .padding(.horizontal, 18)
    }

    private var contentState: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("已归档 \(archivedFavorites.count) 篇")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color(red: 0.52, green: 0.54, blue: 0.57))
                .padding(.horizontal, 18)
                .padding(.top, 8)

            LazyVStack(spacing: 14) {
                ForEach(archivedFavorites) { favorite in
                    Button {
                        selectedFavorite = favorite
                    } label: {
                        FavoriteArticleCard(favorite: favorite)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button {
                            unarchiveFavorite(favorite)
                        } label: {
                            Label("取消归档", systemImage: "arrow.uturn.up")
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
        .padding(.bottom, 40)
    }

    private func deleteFavorite(_ favorite: FavoriteArticle) {
        modelContext.delete(favorite)
        try? modelContext.save()
    }

    private func unarchiveFavorite(_ favorite: FavoriteArticle) {
        favorite.archived = false
        favorite.updatedAt = .now
        try? modelContext.save()
    }
}

struct ArchivedFavoritesView_Previews: PreviewProvider {
    static var previews: some View {
        ArchivedFavoritesView()
            .modelContainer(for: FavoriteArticle.self, inMemory: true)
    }
}
