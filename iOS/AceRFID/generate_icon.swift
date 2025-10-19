#!/usr/bin/env swift

import Foundation
import AppKit
import CoreGraphics

// Generate a placeholder app icon using SF Symbols
func generateAppIcon() {
    let sizes = [20, 29, 40, 58, 60, 76, 80, 87, 120, 152, 167, 180, 1024]

    for size in sizes {
        let image = NSImage(size: NSSize(width: size, height: size))
        image.lockFocus()

        // Gradient background
        let gradient = NSGradient(colors: [
            NSColor(red: 0.1, green: 0.1, blue: 0.2, alpha: 1.0),
            NSColor(red: 0.2, green: 0.15, blue: 0.3, alpha: 1.0)
        ])
        gradient?.draw(in: NSRect(x: 0, y: 0, width: size, height: size), angle: 45)

        // Add SF Symbol (NFC waves)
        let symbolConfig = NSImage.SymbolConfiguration(pointSize: CGFloat(size) * 0.6, weight: .medium)
        if let symbolImage = NSImage(systemSymbolName: "antenna.radiowaves.left.and.right", accessibilityDescription: nil)?.withSymbolConfiguration(symbolConfig) {
            symbolImage.draw(in: NSRect(
                x: CGFloat(size) * 0.2,
                y: CGFloat(size) * 0.2,
                width: CGFloat(size) * 0.6,
                height: CGFloat(size) * 0.6
            ))
        }

        image.unlockFocus()

        // Save as PNG
        if let tiffData = image.tiffRepresentation,
           let bitmapImage = NSBitmapImageRep(data: tiffData),
           let pngData = bitmapImage.representation(using: .png, properties: [:]) {
            let filename = "icon_\(size)x\(size).png"
            try? pngData.write(to: URL(fileURLWithPath: filename))
            print("Generated: \(filename)")
        }

        image.unlockFocus()
    }
}

generateAppIcon()
print("✅ Icon generation complete!")
