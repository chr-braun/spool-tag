//
//  AboutView.swift
//  AceRFID
//
//  About, Legal, and Licenses screen
//

import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                // Same gradient as MainView
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.1, green: 0.1, blue: 0.2),
                        Color(red: 0.2, green: 0.15, blue: 0.3),
                        Color(red: 0.15, green: 0.1, blue: 0.25)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // App Icon & Info
                        appInfoSection

                        // Quick Links
                        quickLinksSection

                        // Legal Section
                        legalSection

                        // Licenses Section
                        licensesSection

                        // Credits
                        creditsSection

                        // Copyright Footer
                        footerSection
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 8) {
                        Image(systemName: "info.circle.fill")
                            .font(.title3)
                            .foregroundColor(.white)
                        Text("About")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white)
                    }
                }
            }
        }
    }

    // MARK: - App Info Section

    private var appInfoSection: some View {
        VStack(spacing: 16) {
            // App Icon Placeholder (replace with actual icon)
            Image(systemName: "antenna.radiowaves.left.and.right.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.white)
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(20)

            Text("Spool Tag")
                .font(.system(.title, design: .rounded))
                .fontWeight(.bold)
                .foregroundColor(.white)

            Text("Version 1.0.0")
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))

            Text("Universal NFC tag manager for 3D printer filament spools")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
        .background(Color.white.opacity(0.08))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
    }

    // MARK: - Quick Links

    private var quickLinksSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "link.circle.fill")
                    .font(.title3)
                    .foregroundColor(.blue)
                Text("Links")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
            }

            VStack(spacing: 12) {
                LinkButton(
                    icon: "globe",
                    title: "GitHub Repository",
                    subtitle: "View source code",
                    url: "https://github.com/[your-username]/spool-tag"
                )

                LinkButton(
                    icon: "doc.text",
                    title: "Documentation",
                    subtitle: "Read the docs",
                    url: "https://github.com/[your-username]/spool-tag/wiki"
                )

                LinkButton(
                    icon: "exclamationmark.bubble",
                    title: "Report Issue",
                    subtitle: "Found a bug?",
                    url: "https://github.com/[your-username]/spool-tag/issues"
                )
            }
        }
        .padding()
        .background(Color.white.opacity(0.08))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
    }

    // MARK: - Legal Section

    private var legalSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "scale.3d")
                    .font(.title3)
                    .foregroundColor(.purple)
                Text("Legal")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
            }

            VStack(spacing: 12) {
                LegalCard(
                    icon: "doc.text.fill",
                    title: "Privacy Policy",
                    description: "We don't collect any data. Everything stays on your device."
                )

                LegalCard(
                    icon: "checkmark.seal.fill",
                    title: "MIT License",
                    description: "Open source and free to use, modify, and distribute."
                )

                LegalCard(
                    icon: "lock.shield.fill",
                    title: "Data Storage",
                    description: "All data is stored locally using SwiftData. No cloud sync."
                )
            }
        }
        .padding()
        .background(Color.white.opacity(0.08))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
    }

    // MARK: - Licenses Section

    private var licensesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "building.columns.fill")
                    .font(.title3)
                    .foregroundColor(.orange)
                Text("Technologies")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
            }

            VStack(spacing: 12) {
                TechnologyCard(
                    name: "SwiftUI",
                    description: "Modern UI framework",
                    license: "Apple SDK License"
                )

                TechnologyCard(
                    name: "SwiftData",
                    description: "Data persistence",
                    license: "Apple SDK License"
                )

                TechnologyCard(
                    name: "CoreNFC",
                    description: "NFC communication",
                    license: "Apple SDK License"
                )

                TechnologyCard(
                    name: "SF Symbols",
                    description: "Interface icons",
                    license: "SF Symbols License"
                )
            }

            Text("No third-party dependencies")
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
                .padding(.top, 8)
        }
        .padding()
        .background(Color.white.opacity(0.08))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
    }

    // MARK: - Credits

    private var creditsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "heart.fill")
                    .font(.title3)
                    .foregroundColor(.red)
                Text("Credits")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
            }

            VStack(alignment: .leading, spacing: 12) {
                CreditItem(
                    title: "Developed by",
                    name: "Christian Braun"
                )

                CreditItem(
                    title: "AI Assistance",
                    name: "Claude by Anthropic"
                )

                CreditItem(
                    title: "Inspired by",
                    name: "3D Printing Community"
                )
            }
        }
        .padding()
        .background(Color.white.opacity(0.08))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
    }

    // MARK: - Footer

    private var footerSection: some View {
        VStack(spacing: 8) {
            Text("© 2025 Christian Braun")
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))

            Text("Made with ❤️ for the 3D printing community")
                .font(.caption2)
                .foregroundColor(.white.opacity(0.5))

            Text("Open Source • Privacy First • No Tracking")
                .font(.caption2)
                .foregroundColor(.white.opacity(0.4))
        }
        .padding()
    }
}

// MARK: - Supporting Views

struct LinkButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let url: String

    var body: some View {
        Button {
            if let url = URL(string: url) {
                UIApplication.shared.open(url)
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(.blue)
                    .frame(width: 30)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.body)
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }

                Spacer()

                Image(systemName: "arrow.up.right")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

struct LegalCard: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.purple)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }

            Spacer()
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

struct TechnologyCard: View {
    let name: String
    let description: String
    let license: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(name)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                Spacer()
                Text(license)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.5))
            }

            Text(description)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

struct CreditItem: View {
    let title: String
    let name: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
            Text(name)
                .font(.body)
                .foregroundColor(.white)
        }
    }
}

#Preview {
    AboutView()
}
