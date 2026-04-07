//
//  EmptyBoxArtwork.swift
//  WenCoffer
//
//  Created by Codex on 2026/4/3.
//

import SwiftUI

struct EmptyBoxArtwork: View {
    var body: some View {
        ZStack {
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.87, green: 0.88, blue: 0.92).opacity(0.28),
                            Color.white.opacity(0.0)
                        ],
                        center: .center,
                        startRadius: 12,
                        endRadius: 110
                    )
                )
                .frame(width: 230, height: 88)
                .offset(y: 58)

            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.92),
                            Color(red: 0.95, green: 0.97, blue: 1.0).opacity(0.3)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 188, height: 188)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.6), lineWidth: 1)
                )
                .blur(radius: 1)
                .offset(y: 12)

            ForEach([
                CGPoint(x: 40, y: 52),
                CGPoint(x: 188, y: 46),
                CGPoint(x: 26, y: 116),
                CGPoint(x: 206, y: 122)
            ], id: \.self) { point in
                Image(systemName: "sparkle")
                    .font(.system(size: point.x < 60 || point.x > 180 ? 13 : 10, weight: .semibold))
                    .foregroundStyle(Color(red: 0.8, green: 0.84, blue: 0.92).opacity(0.85))
                    .position(point)
            }

            HStack(spacing: 52) {
                Capsule()
                    .fill(Color(red: 0.85, green: 0.88, blue: 0.9).opacity(0.6))
                    .frame(width: 12, height: 24)
                Capsule()
                    .fill(Color(red: 0.85, green: 0.88, blue: 0.9).opacity(0.6))
                    .frame(width: 12, height: 24)
            }
            .offset(y: 58)

            // Keep the empty-state illustration vector-based so the project stays light on assets.
            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: 40, y: 70))
                    path.addLine(to: CGPoint(x: 95, y: 40))
                    path.addLine(to: CGPoint(x: 154, y: 69))
                    path.addLine(to: CGPoint(x: 97, y: 98))
                    path.closeSubpath()
                }
                .fill(Color(red: 0.95, green: 0.97, blue: 0.99))
                .shadow(color: Color.white.opacity(0.8), radius: 10, x: 0, y: -3)

                Path { path in
                    path.move(to: CGPoint(x: 40, y: 70))
                    path.addLine(to: CGPoint(x: 40, y: 126))
                    path.addLine(to: CGPoint(x: 97, y: 158))
                    path.addLine(to: CGPoint(x: 97, y: 98))
                    path.closeSubpath()
                }
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.93, green: 0.95, blue: 0.98),
                            Color(red: 0.79, green: 0.83, blue: 0.89)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                Path { path in
                    path.move(to: CGPoint(x: 154, y: 69))
                    path.addLine(to: CGPoint(x: 154, y: 126))
                    path.addLine(to: CGPoint(x: 97, y: 158))
                    path.addLine(to: CGPoint(x: 97, y: 98))
                    path.closeSubpath()
                }
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.83, green: 0.86, blue: 0.91),
                            Color(red: 0.67, green: 0.71, blue: 0.78)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                Path { path in
                    path.move(to: CGPoint(x: 97, y: 40))
                    path.addLine(to: CGPoint(x: 115, y: 15))
                    path.addLine(to: CGPoint(x: 154, y: 36))
                    path.addLine(to: CGPoint(x: 154, y: 69))
                    path.closeSubpath()
                }
                .fill(Color(red: 0.97, green: 0.98, blue: 1.0))

                Path { path in
                    path.move(to: CGPoint(x: 95, y: 40))
                    path.addLine(to: CGPoint(x: 62, y: 22))
                    path.addLine(to: CGPoint(x: 82, y: 8))
                    path.addLine(to: CGPoint(x: 115, y: 15))
                    path.closeSubpath()
                }
                .fill(Color(red: 0.92, green: 0.94, blue: 0.98))

                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .fill(Color.white.opacity(0.85))
                    .frame(width: 18, height: 26)
                    .offset(x: 30, y: 42)
            }
            .frame(width: 194, height: 168)
            .offset(y: 4)
        }
        .drawingGroup()
    }
}

struct EmptyBoxArtwork_Previews: PreviewProvider {
    static var previews: some View {
        EmptyBoxArtwork()
            .frame(width: 230, height: 230)
            .padding()
            .background(Color.white)
    }
}
