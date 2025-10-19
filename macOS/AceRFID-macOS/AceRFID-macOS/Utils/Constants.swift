//
//  Constants.swift
//  AceRFID
//
//  Constants for material types, weights, vendors, and default temperatures
//

import Foundation
import SwiftUI

struct Constants {

    // MARK: - Material Weights

    static let materialWeights = [
        "1 KG",
        "750 G",
        "600 G",
        "500 G",
        "250 G"
    ]

    // MARK: - Filament Types

    static let filamentTypes = [
        "ABS",
        "ASA",
        "HIPS",
        "PA",
        "PA-CF",
        "PC",
        "PETG",
        "PLA",
        "PLA-CF",
        "PVA",
        "PP",
        "TPU"
    ]

    // MARK: - Filament Vendors

    static let filamentVendors = [
        "3Dgenius", "3DJake", "3DXTECH", "3D BEST-Q", "3D Hero", "3D-Fuel",
        "Aceaddity", "AddNorth", "Amazon Basics", "AMOLEN", "Ankermake", "Anycubic",
        "Atomic", "AzureFilm", "BASF", "Bblife", "BCN3D", "Beyond Plastic",
        "California Filament", "Capricorn", "CC3D", "colorFabb", "Comgrow", "Cookiecad",
        "Creality", "CERPRiSE", "Das Filament", "DO3D", "DOW", "DSM", "Duramic",
        "ELEGOO", "Eryone", "Essentium", "eSUN", "Extrudr", "Fiberforce", "Fiberlogy",
        "FilaCube", "Filamentive", "Fillamentum", "FLASHFORGE", "Formfutura", "Francofil",
        "FilamentOne", "Fil X", "GEEETECH", "Giantarm", "Gizmo Dorks", "GreenGate3D",
        "HATCHBOX", "Hello3D", "IC3D", "IEMAI", "IIID Max", "INLAND", "iProspect",
        "iSANMATE", "Justmaker", "Keene Village Plastics", "Kexcelled", "LDO",
        "MakerBot", "MatterHackers", "MIKA3D", "NinjaTek", "Nobufil", "Novamaker",
        "OVERTURE", "OVVNYXE", "Polymaker", "Priline", "Printed Solid", "Protopasta",
        "Prusament", "Push Plastic", "R3D", "Re-pet3D", "Recreus", "Regen",
        "Sain SMART", "SliceWorx", "Snapmaker", "SnoLabs", "Spectrum", "SUNLU",
        "TTYT3D", "Tianse", "UltiMaker", "Valment", "Verbatim", "VO3D", "Voxelab",
        "VOXELPLA", "YOOPAI", "Yousu", "Ziro", "Zyltech"
    ]

    // MARK: - Default Temperatures by Material Type

    static func defaultTemperatures(for type: String) -> (extMin: Int, extMax: Int, bedMin: Int, bedMax: Int) {
        switch type {
        case "ABS":
            return (220, 250, 90, 100)
        case "ASA":
            return (240, 280, 90, 100)
        case "HIPS":
            return (230, 245, 80, 100)
        case "PA":
            return (220, 250, 70, 90)
        case "PA-CF":
            return (260, 280, 80, 100)
        case "PC":
            return (260, 300, 100, 110)
        case "PETG":
            return (230, 250, 70, 90)
        case "PLA":
            return (190, 230, 50, 60)
        case "PLA-CF":
            return (210, 240, 45, 65)
        case "PVA":
            return (215, 225, 45, 60)
        case "PP":
            return (225, 245, 80, 105)
        case "TPU":
            return (210, 230, 25, 60)
        default:
            return (185, 300, 45, 110)
        }
    }

    // MARK: - Preset Colors

    static let presetColors: [Color] = [
        Color(hex: "25C4DA")!,  // Cyan
        Color(hex: "0099A7")!,  // Teal
        Color(hex: "0B359A")!,  // Dark Blue
        Color(hex: "0A4AB6")!,  // Blue
        Color(hex: "11B6EE")!,  // Sky Blue
        Color(hex: "90C6F5")!,  // Light Blue
        Color(hex: "FA7C0C")!,  // Orange
        Color(hex: "F7B30F")!,  // Gold
        Color(hex: "E5C20F")!,  // Yellow
        Color(hex: "B18F2E")!,  // Olive
        Color(hex: "8D766D")!,  // Brown
        Color(hex: "6C4E43")!,  // Dark Brown
        Color(hex: "E62E2E")!,  // Red
        Color(hex: "EE2862")!,  // Pink Red
        Color(hex: "EA2A2B")!,  // Bright Red
        Color(hex: "E83D89")!,  // Magenta
        Color(hex: "AE2E65")!,  // Dark Pink
        Color(hex: "611C8B")!,  // Purple
        Color(hex: "8D60C7")!,  // Lavender
        Color(hex: "B287C9")!,  // Light Purple
        Color(hex: "006764")!,  // Dark Teal
        Color(hex: "018D80")!,  // Turquoise
        Color(hex: "42B5AE")!,  // Aqua
        Color(hex: "1D822D")!,  // Green
        Color(hex: "54B351")!,  // Light Green
        Color(hex: "72E115")!,  // Lime
        Color(hex: "474747")!,  // Dark Gray
        Color(hex: "668798")!,  // Blue Gray
        Color(hex: "B1BEC6")!,  // Light Gray
        Color(hex: "58636E")!,  // Slate
        Color(hex: "F8E911")!,  // Yellow
        Color(hex: "F6D311")!,  // Golden Yellow
        Color(hex: "F2EFCE")!,  // Cream
        Color(hex: "FFFFFF")!,  // White
        Color(hex: "000000")!   // Black
    ]
}
