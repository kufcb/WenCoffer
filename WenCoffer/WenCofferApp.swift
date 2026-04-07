//
//  WenCofferApp.swift
//  WenCoffer 文匣
//
//  Created by 杨业深 on 2026/4/3.
//


import SwiftUI
import SwiftData

@main
struct WenCofferApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: FavoriteArticle.self)
    }
}
