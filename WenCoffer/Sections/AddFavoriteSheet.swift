//
//  AddFavoriteSheet.swift
//  WenCoffer
//
//  Created by Codex on 2026/4/3.
//

import SwiftData
import SwiftUI
import UIKit

struct AddFavoriteSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @FocusState private var isURLFieldFocused: Bool
    @State private var urlText = ""
    @State private var isSaving = false
    @State private var errorMessage: String?

    private let favoriteLibrary = FavoriteLibrary()

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Capsule(style: .continuous)
                .fill(Color(red: 0.84, green: 0.85, blue: 0.88))
                .frame(width: 42, height: 5)
                .frame(maxWidth: .infinity)
                .padding(.top, 10)

            VStack(alignment: .leading, spacing: 8) {
                Text("添加网页收藏")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Color(red: 0.18, green: 0.18, blue: 0.19))

                Text("输入一个网址，文匣会自动读取标题、来源和摘要，并存进你的收藏。")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color(red: 0.46, green: 0.48, blue: 0.52))
            }

            VStack(alignment: .leading, spacing: 12) {
                TextField("https://example.com/article", text: $urlText)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
                    .autocorrectionDisabled()
                    .focused($isURLFieldFocused)
                    .submitLabel(.done)
                    .onSubmit {
                        saveFavorite()
                    }
                    .padding(.horizontal, 18)
                    .frame(height: 56)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .stroke(Color(red: 0.91, green: 0.92, blue: 0.94), lineWidth: 1)
                            )
                    )

                Button(action: pasteURLFromClipboard) {
                    HStack(spacing: 8) {
                        Image(systemName: "doc.on.clipboard")
                            .font(.system(size: 14, weight: .semibold))
                        Text("粘贴网址")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundStyle(Color(red: 0.19, green: 0.39, blue: 0.82))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        Capsule(style: .continuous)
                            .fill(Color(red: 0.91, green: 0.95, blue: 1.0))
                    )
                }
                .buttonStyle(.plain)

                if let errorMessage {
                    Text(errorMessage)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color(red: 0.84, green: 0.32, blue: 0.32))
                }
            }

            Button(action: saveFavorite) {
                HStack(spacing: 10) {
                    if isSaving {
                        ProgressView()
                            .tint(.white)
                    }

                    Text(isSaving ? "正在读取网页…" : "读取并收藏")
                        .font(.system(size: 17, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.28, green: 0.47, blue: 0.98),
                                    Color(red: 0.21, green: 0.36, blue: 0.84)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color(red: 0.27, green: 0.47, blue: 0.94).opacity(0.24), radius: 16, x: 0, y: 8)
                )
            }
            .buttonStyle(.plain)
            .disabled(isSaving || urlText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(isSaving || urlText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.65 : 1)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 24)
        .background(Color(red: 0.98, green: 0.97, blue: 0.95))
        .task {
            isURLFieldFocused = true
        }
    }

    private func saveFavorite() {
        guard !isSaving else {
            return
        }

        errorMessage = nil

        Task { @MainActor in
            isSaving = true
            defer { isSaving = false }

            do {
                _ = try await favoriteLibrary.saveFavorite(from: urlText, in: modelContext)
                dismiss()
            } catch {
                if let localizedError = error as? LocalizedError, let description = localizedError.errorDescription {
                    errorMessage = description
                } else {
                    errorMessage = "收藏失败了，请稍后再试。"
                }
            }
        }
    }

    private func pasteURLFromClipboard() {
        if let text = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty {
            urlText = text
            errorMessage = nil
            isURLFieldFocused = true
        } else {
            errorMessage = "剪贴板里还没有可用的网址。"
        }
    }
}
