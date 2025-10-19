//
//  AddFilamentView.swift
//  AceRFID
//
//  View for adding custom filament materials
//

import SwiftUI
import SwiftData

struct AddFilamentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    @Query private var filaments: [Filament]

    @State private var vendor = "Anycubic"
    @State private var materialType = "PLA"
    @State private var serialNumber = ""
    @State private var customVendor = ""
    @State private var useCustomVendor = false

    @State private var extruderMin = 190
    @State private var extruderMax = 230
    @State private var bedMin = 50
    @State private var bedMax = 60

    var body: some View {
        NavigationView {
            Form {
                Section("Material Information") {
                    Toggle("Custom Vendor", isOn: $useCustomVendor)

                    if useCustomVendor {
                        TextField("Vendor Name", text: $customVendor)
                    } else {
                        Picker("Vendor", selection: $vendor) {
                            ForEach(Constants.filamentVendors, id: \.self) { vendor in
                                Text(vendor).tag(vendor)
                            }
                        }
                    }

                    Picker("Material Type", selection: $materialType) {
                        ForEach(Constants.filamentTypes, id: \.self) { type in
                            Text(type).tag(type)
                        }
                    }
                    .onChange(of: materialType) { newType in
                        updateDefaultTemperatures(for: newType)
                    }

                    TextField("Serial/Name", text: $serialNumber)
                }

                Section("Temperature Settings") {
                    HStack {
                        Text("Extruder Min")
                        Spacer()
                        TextField("°C", value: $extruderMin, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                    }

                    HStack {
                        Text("Extruder Max")
                        Spacer()
                        TextField("°C", value: $extruderMax, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                    }

                    HStack {
                        Text("Bed Min")
                        Spacer()
                        TextField("°C", value: $bedMin, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                    }

                    HStack {
                        Text("Bed Max")
                        Spacer()
                        TextField("°C", value: $bedMax, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                    }
                }
            }
            .navigationTitle("Add Filament")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        addFilament()
                    }
                    .disabled(serialNumber.isEmpty || (useCustomVendor && customVendor.isEmpty))
                }
            }
        }
    }

    private func updateDefaultTemperatures(for type: String) {
        let temps = Constants.defaultTemperatures(for: type)
        extruderMin = temps.extMin
        extruderMax = temps.extMax
        bedMin = temps.bedMin
        bedMax = temps.bedMax
    }

    private func addFilament() {
        let vendorName = useCustomVendor ? customVendor.trimmingCharacters(in: .whitespaces) : vendor
        let name = "\(vendorName) \(materialType) \(serialNumber.trimmingCharacters(in: .whitespaces))"

        let newFilament = Filament(
            position: filaments.count,
            name: name,
            sku: "",
            brand: vendorName,
            extruderTempMin: extruderMin,
            extruderTempMax: extruderMax,
            bedTempMin: bedMin,
            bedTempMax: bedMax,
            isCustom: true
        )

        modelContext.insert(newFilament)
        dismiss()
    }
}

#Preview {
    AddFilamentView()
        .modelContainer(for: Filament.self, inMemory: true)
}
