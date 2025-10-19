//
//  ColorPickerView.swift
//  AceRFID
//
//  Advanced color picker with RGB sliders, alpha, preset colors, and gradient picker
//

import SwiftUI

struct ColorPickerView: View {
    @Binding var selectedColor: Color
    @Binding var alpha: Double
    @Environment(\.dismiss) var dismiss

    @State private var red: Double = 0
    @State private var green: Double = 0
    @State private var blue: Double = 0

    @State private var showRGBSliders = false
    @State private var showGradientPicker = true
    @State private var showPresetColors = true

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {

                    // Color Preview
                    colorPreview

                    // Hex Input
                    hexInput

                    // RGB Sliders Section
                    rgbSlidersSection

                    // Gradient Picker Section
                    gradientPickerSection

                    // Preset Colors Section
                    presetColorsSection

                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Pick Color")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        updateSelectedColor()
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            updateRGBFromColor()
        }
    }

    // MARK: - Color Preview

    private var colorPreview: some View {
        VStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 12)
                .fill(selectedColor.opacity(alpha / 255))
                .frame(height: 100)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )

            // Alpha Slider
            VStack(alignment: .leading, spacing: 5) {
                Text("Alpha: \(Int(alpha))")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Slider(value: $alpha, in: 0...255, step: 1)
                    .onChange(of: alpha) { _ in
                        updateSelectedColor()
                    }
            }
        }
    }

    // MARK: - Hex Input

    private var hexInput: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Hex Color")
                .font(.caption)
                .foregroundColor(.secondary)

            HStack {
                Text("#")
                    .foregroundColor(.secondary)

                Text(colorToHex(selectedColor))
                    .font(.system(.body, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)

                Text(String(format: "%02X", Int(alpha)))
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(.secondary)
            }
        }
    }

    // MARK: - RGB Sliders Section

    private var rgbSlidersSection: some View {
        VStack(spacing: 10) {
            Button(action: { withAnimation { showRGBSliders.toggle() } }) {
                HStack {
                    Text("RGB Sliders")
                        .font(.headline)
                    Spacer()
                    Image(systemName: showRGBSliders ? "chevron.up" : "chevron.down")
                }
                .foregroundColor(.primary)
            }

            if showRGBSliders {
                VStack(spacing: 15) {
                    colorSlider(value: $red, label: "Red", color: .red)
                    colorSlider(value: $green, label: "Green", color: .green)
                    colorSlider(value: $blue, label: "Blue", color: .blue)
                }
                .transition(.opacity)
            }
        }
    }

    private func colorSlider(value: Binding<Double>, label: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(Int(value.wrappedValue))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Slider(value: value, in: 0...255, step: 1)
                .accentColor(color)
                .onChange(of: value.wrappedValue) { _ in
                    updateSelectedColor()
                }
        }
    }

    // MARK: - Gradient Picker Section

    private var gradientPickerSection: some View {
        VStack(spacing: 10) {
            Button(action: { withAnimation { showGradientPicker.toggle() } }) {
                HStack {
                    Text("Gradient Picker")
                        .font(.headline)
                    Spacer()
                    Image(systemName: showGradientPicker ? "chevron.up" : "chevron.down")
                }
                .foregroundColor(.primary)
            }

            if showGradientPicker {
                GradientColorPicker(selectedColor: $selectedColor)
                    .frame(height: 200)
                    .cornerRadius(12)
                    .onChange(of: selectedColor) { _ in
                        updateRGBFromColor()
                    }
                    .transition(.opacity)
            }
        }
    }

    // MARK: - Preset Colors Section

    private var presetColorsSection: some View {
        VStack(spacing: 10) {
            Button(action: { withAnimation { showPresetColors.toggle() } }) {
                HStack {
                    Text("Preset Colors")
                        .font(.headline)
                    Spacer()
                    Image(systemName: showPresetColors ? "chevron.up" : "chevron.down")
                }
                .foregroundColor(.primary)
            }

            if showPresetColors {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 40))], spacing: 10) {
                    ForEach(Constants.presetColors, id: \.self) { color in
                        Circle()
                            .fill(color)
                            .frame(width: 40, height: 40)
                            .overlay(
                                Circle()
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                            .onTapGesture {
                                selectedColor = color
                                updateRGBFromColor()
                            }
                    }
                }
                .transition(.opacity)
            }
        }
    }

    // MARK: - Helper Methods

    private func updateSelectedColor() {
        selectedColor = Color(
            red: red / 255,
            green: green / 255,
            blue: blue / 255
        )
    }

    private func updateRGBFromColor() {
        if let components = UIColor(selectedColor).cgColor.components, components.count >= 3 {
            red = components[0] * 255
            green = components[1] * 255
            blue = components[2] * 255
        }
    }

    private func colorToHex(_ color: Color) -> String {
        guard let components = UIColor(color).cgColor.components, components.count >= 3 else {
            return "0000FF"
        }

        let r = Int(components[0] * 255)
        let g = Int(components[1] * 255)
        let b = Int(components[2] * 255)

        return String(format: "%02X%02X%02X", r, g, b)
    }
}

// MARK: - Gradient Color Picker

struct GradientColorPicker: View {
    @Binding var selectedColor: Color

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Hue gradient
                LinearGradient(
                    gradient: Gradient(colors: [
                        .red, .yellow, .green, .cyan, .blue, .purple, .red
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )

                // Brightness gradient overlay
                LinearGradient(
                    gradient: Gradient(colors: [.white, .clear]),
                    startPoint: .top,
                    endPoint: .bottom
                )

                // Darkness gradient overlay
                LinearGradient(
                    gradient: Gradient(colors: [.clear, .black]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let x = min(max(0, value.location.x), geometry.size.width)
                        let y = min(max(0, value.location.y), geometry.size.height)

                        let hue = x / geometry.size.width
                        let brightness = 1 - (y / geometry.size.height)

                        selectedColor = Color(hue: hue, saturation: 1, brightness: brightness)
                    }
            )
        }
    }
}

#Preview {
    ColorPickerView(selectedColor: .constant(.blue), alpha: .constant(255))
}
