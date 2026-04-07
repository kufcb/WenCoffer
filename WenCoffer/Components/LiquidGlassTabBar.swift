//
//  LiquidGlassTabBar.swift
//  WenCoffer
//
//  Created by Codex on 2026/4/3.
//

import SwiftUI

struct LiquidGlassTabBar: View {
    @Binding var selectedSection: AppSection
    let onAddTap: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            HStack(spacing: 8) {
                ForEach(AppSection.allCases) { section in
                    tabButton(for: section)
                }
            }
            .frame(maxWidth: .infinity)

            accessoryDivider

            AddActionButton(action: onAddTap)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 10)
        .background(tabBarBackground)
    }

    private func tabButton(for section: AppSection) -> some View {
        Button {
            withAnimation(.spring(duration: 0.38, bounce: 0.22)) {
                selectedSection = section
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: section.icon)
                    .font(.system(size: 17, weight: selectedSection == section ? .semibold : .medium))
                Text(section.rawValue)
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(
                selectedSection == section
                ? Color(red: 0.12, green: 0.20, blue: 0.46)
                : Color(red: 0.37, green: 0.38, blue: 0.43)
            )
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .background(selectionBackground(isSelected: selectedSection == section))
        }
        .buttonStyle(.plain)
    }

    // Stack multiple translucent layers to get a softer liquid-glass feel without tying the UI to a single OS version.
    private var tabBarBackground: some View {
        Capsule(style: .continuous)
            .fill(Color.white.opacity(0.18))
            .background(.ultraThinMaterial, in: Capsule(style: .continuous))
            .overlay(
                Capsule(style: .continuous)
                    .stroke(Color.white.opacity(0.72), lineWidth: 1)
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.84),
                                Color.white.opacity(0.18)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
                    .blur(radius: 0.5)
                    .padding(1)
            )
            .shadow(color: Color.black.opacity(0.08), radius: 20, x: 0, y: 10)
            .shadow(color: Color.white.opacity(0.45), radius: 8, x: 0, y: -1)
    }

    private var accessoryDivider: some View {
        Capsule(style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.10),
                        Color.white.opacity(0.76),
                        Color(red: 0.74, green: 0.82, blue: 0.98).opacity(0.26)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: 1, height: 32)
            .opacity(0.9)
    }

    @ViewBuilder
    private func selectionBackground(isSelected: Bool) -> some View {
        if isSelected {
            Capsule(style: .continuous)
                .fill(Color.white.opacity(0.32))
                .background(.regularMaterial, in: Capsule(style: .continuous))
                .overlay(
                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.72),
                                    Color(red: 0.80, green: 0.88, blue: 1.0).opacity(0.52)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .opacity(0.9)
                )
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(Color.white.opacity(0.85), lineWidth: 1)
                )
                .shadow(color: Color(red: 0.65, green: 0.75, blue: 1.0).opacity(0.3), radius: 12, x: 0, y: 6)
        } else {
            Capsule(style: .continuous)
                .fill(Color.clear)
        }
    }
}

struct AddActionButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(Color(red: 0.15, green: 0.22, blue: 0.42))
                .frame(width: 42, height: 42)
                .background(addButtonBackground)
        }
        .buttonStyle(.plain)
    }

    private var addButtonBackground: some View {
        Circle()
            .fill(Color.white.opacity(0.26))
            .background(.regularMaterial, in: Circle())
            .overlay(
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.72),
                                Color(red: 0.76, green: 0.86, blue: 1.0).opacity(0.40)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .opacity(0.96)
            )
            .overlay(
                Circle()
                    .stroke(Color.white.opacity(0.84), lineWidth: 1)
            )
            .shadow(color: Color(red: 0.60, green: 0.73, blue: 1.0).opacity(0.20), radius: 10, x: 0, y: 5)
    }
}

struct LiquidGlassTabBar_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color.white
            LiquidGlassTabBar(selectedSection: .constant(.favorites), onAddTap: {})
                .padding()
        }
    }
}
