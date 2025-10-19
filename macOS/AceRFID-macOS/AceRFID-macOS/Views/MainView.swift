//
//  MainView.swift
//  AceRFID-macOS
//
//  Main view for macOS ACR122U NFC tag reader/writer
//

import SwiftUI
import SwiftData

struct MainView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Filament.position) private var filaments: [Filament]

    @StateObject private var readerManager = ReaderManager()

    @State private var selectedFilament: Filament?
    @State private var selectedWeight = "1 KG"
    @State private var selectedColor: Color = .blue
    @State private var selectedAlpha: Double = 255

    @State private var showColorPicker = false
    @State private var showAddFilament = false

    var body: some View {
        HSplitView {
            // Left Sidebar
            sidebar
                .frame(minWidth: 250, idealWidth: 300, maxWidth: 400)

            // Main Content
            mainContent
                .frame(minWidth: 400, idealWidth: 600)
        }
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button {
                    showAddFilament = true
                } label: {
                    Label("Add Material", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showColorPicker) {
            ColorPickerView(selectedColor: $selectedColor, alpha: $selectedAlpha)
        }
        .sheet(isPresented: $showAddFilament) {
            AddFilamentView()
        }
        .onAppear {
            initializeDatabase()
            readerManager.startReader()
            if let first = filaments.first {
                selectedFilament = first
            }
        }
        .onDisappear {
            readerManager.stopReader()
        }
        .onChange(of: readerManager.tagData) { newData in
            if let data = newData {
                loadTagData(data)
            }
        }
    }

    // MARK: - Sidebar

    private var sidebar: some View {
        VStack(spacing: 0) {
            // Reader Status
            readerStatusView
                .padding()
                .background(Color(NSColor.controlBackgroundColor))

            Divider()

            // Material List
            List(filaments, id: \.id, selection: $selectedFilament) { filament in
                VStack(alignment: .leading, spacing: 4) {
                    Text(filament.name)
                        .font(.headline)
                    Text("\(filament.extruderTempMin)-\(filament.extruderTempMax)°C / \(filament.bedTempMin)-\(filament.bedTempMax)°C")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .tag(filament as Filament?)
            }
        }
    }

    // MARK: - Reader Status

    private var readerStatusView: some View {
        VStack(spacing: 10) {
            HStack {
                Circle()
                    .fill(readerManager.isReaderConnected ? Color.green : Color.red)
                    .frame(width: 10, height: 10)

                Text(readerManager.readerName.isEmpty ? "No Reader" : readerManager.readerName)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()
            }

            if readerManager.isCardPresent {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text("Card Present")
                        .font(.caption)
                    Spacer()
                }

                if !readerManager.cardUID.isEmpty {
                    Text(readerManager.cardUID)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                HStack {
                    Image(systemName: "xmark.circle")
                        .foregroundColor(.secondary)
                    Text("No Card")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                }
            }
        }
    }

    // MARK: - Main Content

    private var mainContent: some View {
        VStack(spacing: 20) {
            // Title
            Text("ACE RFID - NFC Tag Writer")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.top)

            // Material Selection
            materialSection

            // Color Selection
            colorSection

            // Spool Size
            spoolSizeSection

            // Temperature Info
            if let filament = selectedFilament {
                temperatureSection(filament: filament)
            }

            Spacer()

            // Actions
            actionsSection

            // Status Message
            if !readerManager.statusMessage.isEmpty {
                statusView
            }

            Spacer()
        }
        .padding()
    }

    // MARK: - Material Section

    private var materialSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Material")
                .font(.headline)

            Picker("", selection: $selectedFilament) {
                ForEach(filaments, id: \.id) { filament in
                    Text(filament.name).tag(filament as Filament?)
                }
            }
            .pickerStyle(.menu)
            .frame(maxWidth: .infinity)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }

    // MARK: - Color Section

    private var colorSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Color")
                .font(.headline)

            Button {
                showColorPicker = true
            } label: {
                HStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(selectedColor.opacity(selectedAlpha / 255))
                        .frame(width: 40, height: 40)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )

                    Text(colorToHex(selectedColor))
                        .font(.system(.body, design: .monospaced))

                    Spacer()

                    Image(systemName: "paintbrush")
                        .foregroundColor(.secondary)
                }
                .padding(8)
                .background(Color(NSColor.controlBackgroundColor))
                .cornerRadius(6)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }

    // MARK: - Spool Size Section

    private var spoolSizeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Spool Size")
                .font(.headline)

            Picker("", selection: $selectedWeight) {
                ForEach(Constants.materialWeights, id: \.self) { weight in
                    Text(weight).tag(weight)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }

    // MARK: - Temperature Section

    private func temperatureSection(filament: Filament) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Temperature Settings")
                .font(.headline)

            HStack(spacing: 40) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Extruder")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(filament.extruderTempMin)°C - \(filament.extruderTempMax)°C")
                        .font(.title3)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Bed")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(filament.bedTempMin)°C - \(filament.bedTempMax)°C")
                        .font(.title3)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }

    // MARK: - Actions Section

    private var actionsSection: some View {
        HStack(spacing: 20) {
            Button {
                readerManager.readTag { success in
                    // Handle completion
                }
            } label: {
                Label("Read Tag", systemImage: "arrow.down.circle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!readerManager.isCardPresent)

            Button {
                writeTag()
            } label: {
                Label("Write Tag", systemImage: "arrow.up.circle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
            .disabled(!readerManager.isCardPresent || selectedFilament == nil)

            Button {
                readerManager.formatTag { success in
                    // Handle completion
                }
            } label: {
                Label("Format", systemImage: "trash")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(!readerManager.isCardPresent)
        }
        .controlSize(.large)
    }

    // MARK: - Status View

    private var statusView: some View {
        HStack {
            if readerManager.lastError != nil {
                Image(systemName: "exclamationmark.triangle")
                    .foregroundColor(.red)
            } else {
                Image(systemName: "info.circle")
                    .foregroundColor(.blue)
            }

            Text(readerManager.statusMessage)
                .font(.caption)
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(6)
    }

    // MARK: - Helper Methods

    private func initializeDatabase() {
        if filaments.isEmpty {
            for preset in Filament.presets {
                modelContext.insert(preset)
            }
        }
    }

    private func loadTagData(_ data: NFCTagData) {
        if let matchingFilament = filaments.first(where: { $0.name == data.materialName }) {
            selectedFilament = matchingFilament
        }

        selectedColor = data.color
        selectedAlpha = Double(data.alpha)
        selectedWeight = ByteConverter.lengthToWeight(data.length)
    }

    private func writeTag() {
        guard let filament = selectedFilament else { return }

        var tagData = NFCTagData()
        tagData.sku = filament.sku
        tagData.brand = filament.brand
        tagData.materialName = filament.name
        tagData.color = selectedColor
        tagData.alpha = UInt8(selectedAlpha)
        tagData.extruderTempMin = filament.extruderTempMin
        tagData.extruderTempMax = filament.extruderTempMax
        tagData.bedTempMin = filament.bedTempMin
        tagData.bedTempMax = filament.bedTempMax
        tagData.diameter = 175
        tagData.length = ByteConverter.weightToLength(selectedWeight)

        readerManager.writeTag(data: tagData) { success in
            // Handle completion
        }
    }

    private func colorToHex(_ color: Color) -> String {
        guard let components = NSColor(color).cgColor.components, components.count >= 3 else {
            return "#0000FF"
        }

        let r = Int(components[0] * 255)
        let g = Int(components[1] * 255)
        let b = Int(components[2] * 255)

        return String(format: "#%02X%02X%02X", r, g, b)
    }
}

#Preview {
    MainView()
        .modelContainer(for: Filament.self, inMemory: true)
        .frame(width: 900, height: 700)
}
