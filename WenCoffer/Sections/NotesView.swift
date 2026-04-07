//
//  NotesView.swift
//  WenCoffer
//
//  Created by Codex on 2026/4/3.
//

import SwiftUI

struct NotesView: View {
    private let notes: [NotePreview] = [
        .init(
            title: "产品灵感整理",
            excerpt: "把今天看到的收藏交互拆成三个层级：入口、保存动作、回看反馈，后续可以补上批量管理和标签系统。",
            tag: "灵感",
            date: "今天 21:08"
        ),
        .init(
            title: "阅读摘要",
            excerpt: "把一篇长文压缩成 3 个要点，顺手补一条自己的判断，这样回顾的时候信息密度会高很多。",
            tag: "摘要",
            date: "昨天 18:42"
        ),
        .init(
            title: "待整理清单",
            excerpt: "同步下周要写的专题、需要补图的页面以及准备重新打磨的 onboarding 文案。",
            tag: "待办",
            date: "周二 09:15"
        )
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                NotesSummaryCard()
                    .padding(.top, 8)

                Text("最近编辑")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color(red: 0.22, green: 0.22, blue: 0.23))

                ForEach(notes) { note in
                    NotePreviewCard(note: note)
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 140)
        }
    }
}

private struct NotesSummaryCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("本周笔记")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color(red: 0.37, green: 0.39, blue: 0.43))

            HStack(alignment: .bottom, spacing: 10) {
                Text("12")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(red: 0.17, green: 0.19, blue: 0.22))
                Text("篇")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color(red: 0.43, green: 0.46, blue: 0.5))
                Spacer()
                Label("3 条草稿", systemImage: "sparkles.rectangle.stack")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(red: 0.26, green: 0.53, blue: 0.44))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        Capsule(style: .continuous)
                            .fill(Color.white.opacity(0.45))
                    )
            }

            Text("最近一周的记录频率不错，继续把零散灵感沉淀成可回看的笔记。")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Color(red: 0.43, green: 0.45, blue: 0.48))
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.89, green: 0.97, blue: 0.92),
                            Color(red: 0.95, green: 0.98, blue: 0.98)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Color.white.opacity(0.72), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.05), radius: 16, x: 0, y: 10)
        )
    }
}

private struct NotePreviewCard: View {
    let note: NotePreview

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(note.title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color(red: 0.18, green: 0.19, blue: 0.21))

                Spacer(minLength: 12)

                Text(note.date)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color(red: 0.56, green: 0.58, blue: 0.61))
            }

            Text(note.excerpt)
                .font(.system(size: 15, weight: .medium))
                .lineSpacing(3)
                .foregroundStyle(Color(red: 0.42, green: 0.44, blue: 0.47))

            HStack {
                Text(note.tag)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color(red: 0.24, green: 0.56, blue: 0.47))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        Capsule(style: .continuous)
                            .fill(Color(red: 0.90, green: 0.98, blue: 0.93))
                    )

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color(red: 0.67, green: 0.69, blue: 0.73))
            }
        }
        .padding(20)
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

private struct NotePreview: Identifiable {
    let id = UUID()
    let title: String
    let excerpt: String
    let tag: String
    let date: String
}

struct NotesView_Previews: PreviewProvider {
    static var previews: some View {
        NotesView()
    }
}
