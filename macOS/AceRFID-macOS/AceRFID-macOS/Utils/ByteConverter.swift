//
//  ByteConverter.swift
//  AceRFID
//
//  Utility functions for converting between bytes, hex strings, and numbers
//  Mirrors the functionality of Utils.java from Android implementation
//

import Foundation

class ByteConverter {

    // MARK: - Byte to Hex Conversion

    /// Convert byte array to hex string
    static func bytesToHex(_ data: [UInt8], withSpaces: Bool = false) -> String {
        return data.map { String(format: withSpaces ? "%02X " : "%02X", $0) }.joined()
    }

    /// Convert hex string to byte array
    static func hexToBytes(_ hexString: String) -> [UInt8] {
        let hex = hexString.replacingOccurrences(of: " ", with: "")
        var bytes = [UInt8]()
        var index = hex.startIndex

        while index < hex.endIndex {
            let nextIndex = hex.index(index, offsetBy: 2)
            if let byte = UInt8(hex[index..<nextIndex], radix: 16) {
                bytes.append(byte)
            }
            index = nextIndex
        }

        return bytes
    }

    // MARK: - Number Conversion

    /// Convert integer to little-endian 2-byte array
    static func intToBytes(_ value: Int) -> [UInt8] {
        let value16 = UInt16(clamping: value)
        return [UInt8(value16 & 0xFF), UInt8(value16 >> 8)]
    }

    /// Convert little-endian byte array to integer
    static func bytesToInt(_ bytes: [UInt8]) -> Int {
        guard !bytes.isEmpty else { return 0 }

        var result = 0
        for (index, byte) in bytes.enumerated() {
            result |= Int(byte) << (index * 8)
        }

        return result
    }

    // MARK: - Array Operations

    /// Extract subarray from source array
    static func subArray(_ source: [UInt8], startIndex: Int, length: Int) -> [UInt8] {
        guard startIndex >= 0, startIndex < source.count, length > 0 else {
            return []
        }

        let endIndex = min(startIndex + length, source.count)
        return Array(source[startIndex..<endIndex])
    }

    /// Combine multiple byte arrays
    static func combineArrays(_ arrays: [UInt8]...) -> [UInt8] {
        return arrays.flatMap { $0 }
    }

    /// Reverse byte array
    static func reverseArray(_ array: [UInt8]) -> [UInt8] {
        return Array(array.reversed())
    }

    // MARK: - Color Conversion

    /// Parse RGB color from hex string to byte array
    static func parseColorToBytes(_ hexString: String) -> [UInt8] {
        let bytes = hexToBytes(hexString)
        guard bytes.count == 3 else {
            return [0xFF, 0x00, 0x00]
        }
        return reverseArray(bytes)
    }

    /// Parse byte array to hex color string
    static func bytesToColorHex(_ bytes: [UInt8]) -> String {
        guard bytes.count == 3 else {
            return "FF0000"
        }
        let reversed = reverseArray(bytes)
        return bytesToHex(reversed)
    }

    // MARK: - String Conversion

    /// Convert string to fixed-length byte array (padded with zeros)
    static func stringToBytes(_ string: String, length: Int) -> [UInt8] {
        var bytes = [UInt8](string.utf8)

        if bytes.count > length {
            bytes = Array(bytes[0..<length])
        } else if bytes.count < length {
            bytes += [UInt8](repeating: 0, count: length - bytes.count)
        }

        return bytes
    }

    /// Convert byte array to string, trimming null bytes
    static func bytesToString(_ bytes: [UInt8]) -> String {
        let trimmed = bytes.prefix(while: { $0 != 0 })
        return String(bytes: trimmed, encoding: .utf8) ?? ""
    }

    // MARK: - Material Weight Conversion

    static func lengthToWeight(_ length: Int) -> String {
        switch length {
        case 330: return "1 KG"
        case 247: return "750 G"
        case 198: return "600 G"
        case 165: return "500 G"
        case 82: return "250 G"
        default: return "1 KG"
        }
    }

    static func weightToLength(_ weight: String) -> Int {
        switch weight {
        case "1 KG": return 330
        case "750 G": return 247
        case "600 G": return 198
        case "500 G": return 165
        case "250 G": return 82
        default: return 330
        }
    }

    // MARK: - Data Validation

    static func isValidTagData(_ data: [UInt8]) -> Bool {
        return data.contains(where: { $0 != 0 })
    }
}
