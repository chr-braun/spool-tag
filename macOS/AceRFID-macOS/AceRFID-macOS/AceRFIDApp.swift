//
//  AceRFIDApp.swift
//  AceRFID-macOS
//
//  Main app entry point for macOS
//

import SwiftUI
import SwiftData

@main
struct AceRFIDApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Filament.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            MainView()
                .frame(minWidth: 800, minHeight: 600)
        }
        .modelContainer(sharedModelContainer)
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}
