//
//  SectionHeaderView.swift
//  WenCoffer
//
//  Created by Codex on 2026/4/3.
//

import SwiftUI

struct SectionHeaderView: View {
    let section: AppSection

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(section.rawValue)
                    .font(.system(size: 31, weight: .bold))
                    .foregroundStyle(Color(red: 0.18, green: 0.17, blue: 0.16))

                Text(section.subtitle)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color(red: 0.53, green: 0.53, blue: 0.53))
            }

            Spacer(minLength: 12)

            HStack(spacing: 14) {
                HeaderActionButton(icon: "line.3.horizontal.decrease.circle")
                HeaderActionButton(icon: "magnifyingglass")
            }
        }
        .padding(.bottom, 20)
    }
}

private struct HeaderActionButton: View {
    let icon: String

    var body: some View {
        Button {
        } label: {
            Image(systemName: icon)
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(Color(red: 0.23, green: 0.23, blue: 0.23))
                .frame(width: 50, height: 50)
                .background(
                    Circle()
                        .fill(Color.white.opacity(0.45))
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.68), lineWidth: 1)
                        )
                        .shadow(color: Color.black.opacity(0.06), radius: 14, x: 0, y: 8)
                )
        }
        .buttonStyle(.plain)
    }
}

struct SectionHeaderView_Previews: PreviewProvider {
    static var previews: some View {
        SectionHeaderView(section: .favorites)
            .padding()
            .background(Color.white)
    }
}
