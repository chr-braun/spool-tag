//
//  IconGeneratorView.swift
//  AceRFID
//
//  Helper view to export app icon - Add to MainView toolbar for testing
//

import SwiftUI

struct IconGeneratorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showingExportSuccess = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()

                VStack(spacing: 30) {
                    Text("App Icon Generator")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("Take a screenshot of the icon below")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))

                    // Icon Preview
                    AppIconView()
                        .frame(width: 350, height: 350)
                        .cornerRadius(80)
                        .shadow(color: .black.opacity(0.5), radius: 20, x: 0, y: 10)

                    VStack(spacing: 16) {
                        Text("Instructions:")
                            .font(.headline)
                            .foregroundColor(.white)

                        VStack(alignment: .leading, spacing: 12) {
                            InstructionRow(number: "1", text: "Take a screenshot (Power + Volume Up)")
                            InstructionRow(number: "2", text: "Open Photos app and crop to square")
                            InstructionRow(number: "3", text: "Export and use in Xcode Assets.xcassets")
                            InstructionRow(number: "4", text: "Use appicon.co to generate all sizes")
                        }
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(16)
                    }

                    Spacer()
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
}

struct InstructionRow: View {
    let number: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Text(number)
                .font(.headline)
                .foregroundColor(.black)
                .frame(width: 30, height: 30)
                .background(Color.cyan)
                .cornerRadius(15)

            Text(text)
                .font(.subheadline)
                .foregroundColor(.white)

            Spacer()
        }
    }
}

// Full-screen version for perfect 1024x1024 screenshot
struct FullScreenIconView: View {
    var body: some View {
        GeometryReader { geometry in
            AppIconView()
                .frame(width: geometry.size.width, height: geometry.size.width)
                .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }
        .background(Color.black)
        .ignoresSafeArea()
    }
}

#Preview("Icon Generator") {
    IconGeneratorView()
}

#Preview("Full Screen Icon") {
    FullScreenIconView()
}
