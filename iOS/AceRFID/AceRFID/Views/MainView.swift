//
//  MainView.swift
//  AceRFID
//
//  Main view for reading and writing NFC tags
//

import SwiftUI
import SwiftData

struct MainView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Filament.position) private var filaments: [Filament]

    @StateObject private var nfcManager = NFCManager()

    @State private var selectedFilament: Filament?
    @State private var selectedWeight = "1 KG"
    @State private var selectedColor: Color = .blue
    @State private var selectedAlpha: Double = 255
    @State private var autoRead = false

    @State private var showColorPicker = false
    @State private var showAddFilament = false
    @State private var showAbout = false
    @State private var showIconGenerator = false

    var body: some View {
        NavigationView {
            ZStack {
                // Modern gradient background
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
                        // Tag Info Card
                        if !nfcManager.tagUID.isEmpty {
                            tagInfoCard
                        }

                        // Material Card
                        materialCard

                        // Color Card
                        colorCard

                        // Spool Size Card
                        spoolSizeCard

                        // Temperature Card
                        if let filament = selectedFilament {
                            temperatureCard(filament: filament)
                        }

                        // Action Buttons
                        actionButtons

                        // Status Message
                        if !nfcManager.lastMessage.isEmpty {
                            statusMessage
                        }
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 8) {
                        Image(systemName: "antenna.radiowaves.left.and.right")
                            .font(.title3)
                            .foregroundColor(.white)
                        Text("Spool Tag")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        nfcManager.debugMode.toggle()
                    } label: {
                        Image(systemName: nfcManager.debugMode ? "ladybug.fill" : "ladybug")
                            .foregroundColor(nfcManager.debugMode ? .orange : .white.opacity(0.7))
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        Button {
                            showAbout = true
                        } label: {
                            Image(systemName: "info.circle")
                                .foregroundColor(.white)
                        }

                        Button {
                            showIconGenerator = true
                        } label: {
                            Image(systemName: "app.badge")
                                .foregroundColor(.white.opacity(0.7))
                        }

                        Button {
                            showAddFilament = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.white)
                        }
                    }
                }
            }
            .sheet(isPresented: $showColorPicker) {
                ColorPickerView(selectedColor: $selectedColor, alpha: $selectedAlpha)
            }
            .sheet(isPresented: $showAddFilament) {
                AddFilamentView()
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
            }
            .sheet(isPresented: $showIconGenerator) {
                IconGeneratorView()
            }
            .onAppear {
                initializeDatabase()
                if let first = filaments.first {
                    selectedFilament = first
                }
            }
            .onChange(of: nfcManager.tagData) { newData in
                if let data = newData {
                    loadTagData(data)
                }
            }
        }
    }

    // MARK: - Tag Info Card

    private var tagInfoCard: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "wave.3.right.circle.fill")
                    .font(.title2)
                    .foregroundColor(.green)
                Text("Tag Detected")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
            }
            .padding()
            .background(Color.white.opacity(0.1))

            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("UID")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                        Text(nfcManager.tagUID)
                            .font(.system(.body, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    Spacer()
                }

                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Type")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                        Text(nfcManager.tagType)
                            .font(.body)
                            .foregroundColor(.white)
                    }
                    Spacer()
                }
            }
            .padding()
        }
        .background(Color.white.opacity(0.08))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
    }

    // MARK: - Material Card

    private var materialCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "cube.fill")
                    .font(.title3)
                    .foregroundColor(.blue)
                Text("Material")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
            }

            Menu {
                ForEach(filaments, id: \.id) { filament in
                    Button {
                        selectedFilament = filament
                    } label: {
                        HStack {
                            Text(filament.name)
                            if selectedFilament?.id == filament.id {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack {
                    Text(selectedFilament?.name ?? "Select Material")
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(12)
            }
        }
        .padding()
        .background(Color.white.opacity(0.08))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
    }

    // MARK: - Color Card

    private var colorCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "paintpalette.fill")
                    .font(.title3)
                    .foregroundColor(.purple)
                Text("Color")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
            }

            Button {
                showColorPicker = true
            } label: {
                HStack(spacing: 16) {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(selectedColor.opacity(selectedAlpha / 255))
                        .frame(width: 60, height: 60)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                        )

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Selected Color")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                        Text(colorToHex(selectedColor))
                            .font(.system(.body, design: .monospaced))
                            .foregroundColor(.white)
                        Text("Alpha: \(Int(selectedAlpha))")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(12)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(Color.white.opacity(0.08))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
    }

    // MARK: - Spool Size Card

    private var spoolSizeCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "scalemass.fill")
                    .font(.title3)
                    .foregroundColor(.orange)
                Text("Spool Size")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Constants.materialWeights, id: \.self) { weight in
                        Button {
                            selectedWeight = weight
                        } label: {
                            Text(weight)
                                .font(.system(.body, design: .rounded))
                                .fontWeight(.medium)
                                .foregroundColor(selectedWeight == weight ? .black : .white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(
                                    selectedWeight == weight ?
                                        Color.white : Color.white.opacity(0.1)
                                )
                                .cornerRadius(12)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.08))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
    }

    // MARK: - Temperature Card

    private func temperatureCard(filament: Filament) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "thermometer.medium")
                    .font(.title3)
                    .foregroundColor(.red)
                Text("Temperature")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
            }

            HStack(spacing: 16) {
                // Extruder Temp
                VStack(spacing: 8) {
                    Image(systemName: "flame.fill")
                        .font(.title2)
                        .foregroundColor(.orange)

                    Text("Extruder")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))

                    Text("\(filament.extruderTempMin)°C")
                        .font(.system(.title3, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("to")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.5))

                    Text("\(filament.extruderTempMax)°C")
                        .font(.system(.title3, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(16)

                // Bed Temp
                VStack(spacing: 8) {
                    Image(systemName: "square.3.layers.3d")
                        .font(.title2)
                        .foregroundColor(.cyan)

                    Text("Bed")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))

                    Text("\(filament.bedTempMin)°C")
                        .font(.system(.title3, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("to")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.5))

                    Text("\(filament.bedTempMax)°C")
                        .font(.system(.title3, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(16)
            }
        }
        .padding()
        .background(Color.white.opacity(0.08))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        VStack(spacing: 16) {
            // Read Button
            Button {
                nfcManager.readTag()
            } label: {
                HStack(spacing: 12) {
                    if nfcManager.isReading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "antenna.radiowaves.left.and.right")
                            .font(.title3)
                    }
                    Text(nfcManager.isReading ? "Reading..." : "Read Tag")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .foregroundColor(.white)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.8)]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: .blue.opacity(0.5), radius: 10, x: 0, y: 5)
            }
            .disabled(nfcManager.isReading || nfcManager.isWriting)
            .opacity((nfcManager.isReading || nfcManager.isWriting) ? 0.6 : 1.0)

            // Write Button
            Button {
                writeTag()
            } label: {
                HStack(spacing: 12) {
                    if nfcManager.isWriting {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "arrow.down.doc.fill")
                            .font(.title3)
                    }
                    Text(nfcManager.isWriting ? "Writing..." : "Write Tag")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .foregroundColor(.white)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.green, Color.green.opacity(0.8)]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: .green.opacity(0.5), radius: 10, x: 0, y: 5)
            }
            .disabled(nfcManager.isReading || nfcManager.isWriting || selectedFilament == nil)
            .opacity((nfcManager.isReading || nfcManager.isWriting || selectedFilament == nil) ? 0.6 : 1.0)
        }
    }

    // MARK: - Status Message

    private var statusMessage: some View {
        HStack(spacing: 12) {
            Image(systemName: nfcManager.lastMessage.contains("✓") ? "checkmark.circle.fill" : "info.circle.fill")
                .foregroundColor(nfcManager.lastMessage.contains("✓") ? .green : .blue)

            Text(nfcManager.lastMessage)
                .font(.subheadline)
                .foregroundColor(.white)

            Spacer()
        }
        .padding()
        .background(Color.white.opacity(0.15))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 3)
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
        // Find matching filament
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

        nfcManager.writeTag(data: tagData)
    }

    private func colorToHex(_ color: Color) -> String {
        guard let components = UIColor(color).cgColor.components, components.count >= 3 else {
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
}
