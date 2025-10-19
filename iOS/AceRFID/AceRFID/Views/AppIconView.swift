//
//  AppIconView.swift
//  AceRFID
//
//  App Icon Generator - Screenshot this view at 1024x1024
//

import SwiftUI

struct AppIconView: View {
    var body: some View {
        ZStack {
            // Gradient Background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.2),
                    Color(red: 0.25, green: 0.15, blue: 0.35),
                    Color(red: 0.15, green: 0.2, blue: 0.3)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Main Icon Content
            VStack(spacing: 0) {
                Spacer()

                // NFC Waves + Spool Icon
                ZStack {
                    // Outer NFC waves
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.cyan.opacity(0.3), Color.cyan.opacity(0.1)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 8
                        )
                        .frame(width: 280, height: 280)

                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.cyan.opacity(0.5), Color.cyan.opacity(0.2)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 8
                        )
                        .frame(width: 220, height: 220)

                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.cyan.opacity(0.7), Color.cyan.opacity(0.3)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 8
                        )
                        .frame(width: 160, height: 160)

                    // Center Spool
                    ZStack {
                        // Outer ring (spool rim)
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.white, Color.white.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 120, height: 120)
                            .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)

                        // Inner hole
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.15, green: 0.1, blue: 0.25),
                                        Color(red: 0.2, green: 0.15, blue: 0.3)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 60, height: 60)

                        // Center dot (spool center)
                        Circle()
                            .fill(Color.white.opacity(0.9))
                            .frame(width: 30, height: 30)

                        // Filament texture lines
                        ForEach(0..<8) { i in
                            Rectangle()
                                .fill(Color.white.opacity(0.2))
                                .frame(width: 2, height: 35)
                                .offset(y: -42.5)
                                .rotationEffect(.degrees(Double(i) * 45))
                        }
                    }

                    // NFC Tag indicator (small chip symbol)
                    VStack(spacing: 2) {
                        Rectangle()
                            .fill(Color.orange)
                            .frame(width: 20, height: 3)
                            .cornerRadius(1.5)

                        HStack(spacing: 2) {
                            Rectangle()
                                .fill(Color.orange)
                                .frame(width: 3, height: 15)
                                .cornerRadius(1.5)

                            Rectangle()
                                .fill(Color.orange.opacity(0.3))
                                .frame(width: 14, height: 15)
                                .cornerRadius(2)

                            Rectangle()
                                .fill(Color.orange)
                                .frame(width: 3, height: 15)
                                .cornerRadius(1.5)
                        }
                    }
                    .offset(x: 50, y: -50)
                    .shadow(color: .orange.opacity(0.5), radius: 5)
                }

                Spacer()

                // Optional: App name (remove for final icon)
                // Text("Spool Tag")
                //     .font(.system(size: 60, weight: .bold, design: .rounded))
                //     .foregroundColor(.white)
                //     .shadow(color: .black.opacity(0.3), radius: 10)
            }
        }
        .frame(width: 1024, height: 1024)
    }
}

// Preview with both light and dark backgrounds
struct AppIconView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            AppIconView()
                .previewLayout(.fixed(width: 1024, height: 1024))
                .previewDisplayName("App Icon 1024x1024")

            AppIconView()
                .previewLayout(.fixed(width: 512, height: 512))
                .previewDisplayName("App Icon 512x512")

            // Home screen preview
            ZStack {
                Color.black
                AppIconView()
                    .frame(width: 180, height: 180)
                    .cornerRadius(40)
            }
            .previewLayout(.fixed(width: 200, height: 200))
            .previewDisplayName("iOS Home Screen Size")
        }
    }
}

#Preview {
    AppIconView()
}
