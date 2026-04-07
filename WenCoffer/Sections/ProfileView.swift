//
//  ProfileView.swift
//  WenCoffer
//
//  Created by Codex on 2026/4/3.
//

import SwiftUI
import SwiftData

struct ProfileView: View {
    @Query(filter: #Predicate<FavoriteArticle> { !$0.archived }, sort: \FavoriteArticle.updatedAt, order: .reverse) private var favorites: [FavoriteArticle]
    @Query(filter: #Predicate<FavoriteArticle> { $0.archived }, sort: \FavoriteArticle.updatedAt, order: .reverse) private var archivedFavorites: [FavoriteArticle]
    @State private var showArchivedView = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                ProfileHeroCard()
                    .padding(.top, 8)

                HStack(spacing: 12) {
                    ProfileStatCard(value: "\(favorites.count)", title: "收藏")
                    ProfileStatCard(value: "24", title: "笔记")
                    Button {
                        showArchivedView = true
                    } label: {
                        ProfileStatCard(value: "\(archivedFavorites.count)", title: "归档")
                    }
                    .buttonStyle(.plain)
                }

                VStack(spacing: 12) {
                    ProfileMenuRow(icon: "paintbrush.pointed", title: "界面偏好", subtitle: "主题、字体大小与阅读样式")
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 140)
        }
        .sheet(isPresented: $showArchivedView) {
            ArchivedFavoritesView()
        }
    }
}

private struct ProfileHeroCard: View {
    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.99, green: 0.82, blue: 0.63),
                            Color(red: 0.95, green: 0.66, blue: 0.35)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 70, height: 70)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(.white)
                )

            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 8) {
                    Text("文匣用户")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Color(red: 0.19, green: 0.19, blue: 0.2))
                }

                Text("上次同步于今天 20:46")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color(red: 0.47, green: 0.49, blue: 0.52))
            }

            Spacer(minLength: 0)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 1.0, green: 0.95, blue: 0.9),
                            Color(red: 0.98, green: 0.99, blue: 0.97)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Color.white.opacity(0.76), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.05), radius: 16, x: 0, y: 10)
        )
    }
}

private struct ProfileStatCard: View {
    let value: String
    let title: String

    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 0.19, green: 0.2, blue: 0.22))
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color(red: 0.52, green: 0.54, blue: 0.57))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.white.opacity(0.84))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.white.opacity(0.76), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 8)
        )
    }
}

private struct ProfileMenuRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.75))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color(red: 0.31, green: 0.39, blue: 0.65))
                )

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color(red: 0.2, green: 0.21, blue: 0.22))
                Text(subtitle)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color(red: 0.53, green: 0.55, blue: 0.58))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color(red: 0.69, green: 0.7, blue: 0.74))
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color.white.opacity(0.82))
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(Color.white.opacity(0.78), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.05), radius: 14, x: 0, y: 10)
        )
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
            .modelContainer(for: FavoriteArticle.self, inMemory: true)
    }
}
