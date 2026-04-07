//
//  AppSection.swift
//  WenCoffer
//
//  Created by Codex on 2026/4/3.
//

import SwiftUI

enum AppSection: String, CaseIterable, Identifiable {
    case favorites = "收藏"
    case notes = "笔记"
    case profile = "我的"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .favorites:
            return "bookmark.fill"
        case .notes:
            return "note.text"
        case .profile:
            return "person"
        }
    }

    var subtitle: String {
        switch self {
        case .favorites:
            return "把值得回看的内容都留在这里"
        case .notes:
            return "整理灵感、记录思考与待办"
        case .profile:
            return "常用偏好设置"
        }
    }

    var accent: Color {
        switch self {
        case .favorites:
            return Color(red: 0.35, green: 0.48, blue: 0.98)
        case .notes:
            return Color(red: 0.33, green: 0.67, blue: 0.56)
        case .profile:
            return Color(red: 0.91, green: 0.61, blue: 0.28)
        }
    }
}
