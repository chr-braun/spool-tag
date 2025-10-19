//
//  NFCTagData.swift
//  AceRFID
//
//  Data structure for NFC tag content
//  Maps to the 144-byte MIFARE Ultralight C structure (pages 4-36)
//

import Foundation
import SwiftUI

struct NFCTagData: Equatable {
    static func == (lhs: NFCTagData, rhs: NFCTagData) -> Bool {
        return lhs.sku == rhs.sku &&
               lhs.brand == rhs.brand &&
               lhs.materialName == rhs.materialName &&
               lhs.alpha == rhs.alpha &&
               lhs.extruderTempMin == rhs.extruderTempMin &&
               lhs.extruderTempMax == rhs.extruderTempMax &&
               lhs.bedTempMin == rhs.bedTempMin &&
               lhs.bedTempMax == rhs.bedTempMax &&
               lhs.diameter == rhs.diameter &&
               lhs.length == rhs.length
        // Note: Color comparison excluded as SwiftUI.Color is not Equatable
    }

    var sku: String
    var brand: String
    var materialName: String
    var color: Color
    var alpha: UInt8
    var extruderTempMin: Int
    var extruderTempMax: Int
    var bedTempMin: Int
    var bedTempMax: Int
    var diameter: Int
    var length: Int

    init() {
        self.sku = ""
        self.brand = ""
        self.materialName = "PLA"
        self.color = .blue
        self.alpha = 255
        self.extruderTempMin = 190
        self.extruderTempMax = 230
        self.bedTempMin = 50
        self.bedTempMax = 60
        self.diameter = 175
        self.length = 330
    }

    // MARK: - Encoding to Bytes

    /// Convert tag data to 144-byte array for NFC writing
    func toBytes() -> [UInt8] {
        var data = [UInt8](repeating: 0, count: 144)

        // Page 4 (offset 0): Header
        data[0] = 0x7B  // {
        data[1] = 0x00
        data[2] = 0x65  // e
        data[3] = 0x00

        // Pages 5-9 (offset 4-23): SKU (20 bytes)
        let skuBytes = ByteConverter.stringToBytes(sku, length: 20)
        data.replaceSubrange(4..<24, with: skuBytes)

        // Pages 10-14 (offset 24-43): Brand (20 bytes)
        let brandBytes = ByteConverter.stringToBytes(brand, length: 20)
        data.replaceSubrange(24..<44, with: brandBytes)

        // Pages 15-18 (offset 44-59): Material Name (16 bytes)
        let nameBytes = ByteConverter.stringToBytes(materialName, length: 16)
        data.replaceSubrange(44..<60, with: nameBytes)

        // Page 20 (offset 64-67): Color (ARGB)
        let rgbComponents = color.rgbComponents
        var colorBytes: [UInt8] = [alpha]
        colorBytes.append(contentsOf: ByteConverter.parseColorToBytes(rgbComponents))
        data.replaceSubrange(64..<68, with: colorBytes)

        // Page 24 (offset 80-83): Extruder Temperature
        let extTempBytes = ByteConverter.intToBytes(extruderTempMin) + ByteConverter.intToBytes(extruderTempMax)
        data.replaceSubrange(80..<84, with: extTempBytes)

        // Page 29 (offset 100-103): Bed Temperature
        let bedTempBytes = ByteConverter.intToBytes(bedTempMin) + ByteConverter.intToBytes(bedTempMax)
        data.replaceSubrange(100..<104, with: bedTempBytes)

        // Page 30 (offset 104-107): Diameter and Length
        let diameterBytes = ByteConverter.intToBytes(diameter)
        let lengthBytes = ByteConverter.intToBytes(length)
        data.replaceSubrange(104..<106, with: diameterBytes)
        data.replaceSubrange(106..<108, with: lengthBytes)

        // Page 31 (offset 108-111): Unknown data
        data[108] = 0xE8
        data[109] = 0x03
        data[110] = 0x00
        data[111] = 0x00

        return data
    }

    // MARK: - Decoding from Bytes

    /// Parse 144-byte array from NFC tag
    static func fromBytes(_ data: [UInt8]) -> NFCTagData? {
        guard data.count >= 144 else { return nil }
        guard data[0] != 0x00 else { return nil }  // Empty tag

        var tagData = NFCTagData()

        // Parse SKU
        tagData.sku = ByteConverter.bytesToString(ByteConverter.subArray(data, startIndex: 4, length: 16))

        // Parse Brand
        tagData.brand = ByteConverter.bytesToString(ByteConverter.subArray(data, startIndex: 24, length: 16))

        // Parse Material Name
        tagData.materialName = ByteConverter.bytesToString(ByteConverter.subArray(data, startIndex: 44, length: 16))

        // Parse Color (ARGB)
        tagData.alpha = data[64]
        let colorBytes = ByteConverter.subArray(data, startIndex: 65, length: 3)
        let colorHex = ByteConverter.bytesToColorHex(colorBytes)

        // Handle Anycubic's black color fix (010101 -> 000000)
        let fixedColorHex = colorHex == "010101" ? "000000" : colorHex
        tagData.color = Color(hex: fixedColorHex) ?? .blue

        // Parse Temperatures
        tagData.extruderTempMin = ByteConverter.bytesToInt(ByteConverter.subArray(data, startIndex: 80, length: 2))
        tagData.extruderTempMax = ByteConverter.bytesToInt(ByteConverter.subArray(data, startIndex: 82, length: 2))
        tagData.bedTempMin = ByteConverter.bytesToInt(ByteConverter.subArray(data, startIndex: 100, length: 2))
        tagData.bedTempMax = ByteConverter.bytesToInt(ByteConverter.subArray(data, startIndex: 102, length: 2))

        // Parse Diameter and Length
        tagData.diameter = ByteConverter.bytesToInt(ByteConverter.subArray(data, startIndex: 104, length: 2))
        tagData.length = ByteConverter.bytesToInt(ByteConverter.subArray(data, startIndex: 106, length: 2))

        return tagData
    }
}

// MARK: - Color Extensions

extension Color {
    init?(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0

        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64

        switch hex.count {
        case 6: // RGB
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            return nil
        }

        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: 1)
    }

    var rgbComponents: String {
        guard let components = UIColor(self).cgColor.components, components.count >= 3 else {
            return "0000FF"
        }

        let r = Int(components[0] * 255)
        let g = Int(components[1] * 255)
        let b = Int(components[2] * 255)

        return String(format: "%02X%02X%02X", r, g, b)
    }
}
