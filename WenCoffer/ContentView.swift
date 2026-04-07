//
//  ContentView.swift
//  WenCoffer
//
//  Created by 杨业深 on 2026/4/3.
//


import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var selectedSection: AppSection = .favorites
    @State private var isShowingAddFavoriteSheet = false

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [
                    Color(red: 0.98, green: 0.98, blue: 0.97),
                    Color(red: 0.98, green: 0.97, blue: 0.95),
                    Color.white
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                SectionHeaderView(section: selectedSection)
                    .padding(.horizontal, 18)
                    .padding(.top, 24)

                currentSectionView
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

            bottomControls
                .padding(.horizontal, 22)
                .padding(.bottom, 24)
        }
        .sheet(isPresented: $isShowingAddFavoriteSheet) {
            AddFavoriteSheet()
                .presentationDetents([.height(300)])
                .presentationDragIndicator(.hidden)
                .presentationCornerRadius(32)
        }
    }

    // Keep the active section in one place so the header and bottom nav stay synchronized.
    @ViewBuilder
    private var currentSectionView: some View {
        switch selectedSection {
            case .favorites:
                FavoritesView()
            case .notes:
                NotesView()
            case .profile:
                ProfileView()
        }
    }

    private var bottomControls: some View {
        LiquidGlassTabBar(selectedSection: $selectedSection, onAddTap: handleAddTap)
            .frame(maxWidth: .infinity)
    }

    private func handleAddTap() {
        if selectedSection != .favorites {
            withAnimation(.spring(duration: 0.38, bounce: 0.22)) {
                selectedSection = .favorites
            }
        }

        isShowingAddFavoriteSheet = true
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .modelContainer(for: FavoriteArticle.self, inMemory: true)
    }
}
