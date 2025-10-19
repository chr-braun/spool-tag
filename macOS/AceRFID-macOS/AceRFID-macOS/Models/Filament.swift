//
//  Filament.swift
//  AceRFID
//
//  Data model for filament materials
//

import Foundation
import SwiftData

@Model
class Filament {
    @Attribute(.unique) var id: UUID
    var position: Int
    var name: String
    var sku: String
    var brand: String
    var extruderTempMin: Int
    var extruderTempMax: Int
    var bedTempMin: Int
    var bedTempMax: Int
    var isCustom: Bool

    init(position: Int = 0,
         name: String,
         sku: String = "",
         brand: String = "",
         extruderTempMin: Int = 190,
         extruderTempMax: Int = 230,
         bedTempMin: Int = 50,
         bedTempMax: Int = 60,
         isCustom: Bool = false) {
        self.id = UUID()
        self.position = position
        self.name = name
        self.sku = sku
        self.brand = brand
        self.extruderTempMin = extruderTempMin
        self.extruderTempMax = extruderTempMax
        self.bedTempMin = bedTempMin
        self.bedTempMax = bedTempMax
        self.isCustom = isCustom
    }

    var temperatures: (extMin: Int, extMax: Int, bedMin: Int, bedMax: Int) {
        return (extruderTempMin, extruderTempMax, bedTempMin, bedTempMax)
    }
}

// MARK: - Preset Materials
extension Filament {
    static var presets: [Filament] {
        return [
            Filament(position: 0, name: "ABS", sku: "SHABBK-102", brand: "AC",
                    extruderTempMin: 220, extruderTempMax: 250, bedTempMin: 90, bedTempMax: 100),

            Filament(position: 1, name: "ASA",
                    extruderTempMin: 240, extruderTempMax: 280, bedTempMin: 90, bedTempMax: 100),

            Filament(position: 2, name: "PETG",
                    extruderTempMin: 230, extruderTempMax: 250, bedTempMin: 70, bedTempMax: 90),

            Filament(position: 3, name: "PLA", sku: "AHPLBK-101", brand: "AC",
                    extruderTempMin: 190, extruderTempMax: 230, bedTempMin: 50, bedTempMax: 60),

            Filament(position: 4, name: "PLA+", sku: "AHPLPBK-102", brand: "AC",
                    extruderTempMin: 210, extruderTempMax: 230, bedTempMin: 45, bedTempMax: 60),

            Filament(position: 5, name: "PLA Glow",
                    extruderTempMin: 190, extruderTempMax: 230, bedTempMin: 50, bedTempMax: 60),

            Filament(position: 6, name: "PLA High Speed", sku: "AHHSBK-103", brand: "AC",
                    extruderTempMin: 190, extruderTempMax: 230, bedTempMin: 50, bedTempMax: 60),

            Filament(position: 7, name: "PLA Marble",
                    extruderTempMin: 200, extruderTempMax: 230, bedTempMin: 50, bedTempMax: 60),

            Filament(position: 8, name: "PLA Matte", sku: "HYGBK-102", brand: "AC",
                    extruderTempMin: 190, extruderTempMax: 230, bedTempMin: 55, bedTempMax: 65),

            Filament(position: 9, name: "PLA SE",
                    extruderTempMin: 190, extruderTempMax: 230, bedTempMin: 55, bedTempMax: 65),

            Filament(position: 10, name: "PLA Silk", sku: "AHSCWH-102", brand: "AC",
                    extruderTempMin: 200, extruderTempMax: 230, bedTempMin: 55, bedTempMax: 65),

            Filament(position: 11, name: "TPU", sku: "STPBK-101", brand: "AC",
                    extruderTempMin: 210, extruderTempMax: 230, bedTempMin: 25, bedTempMax: 60)
        ]
    }
}
