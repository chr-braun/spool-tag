# ACE RFID - iOS Application

Native iOS app for programming and managing RFID tags for Anycubic 3D printers.

## Features

✅ **NFC Tag Reading** - Read MIFARE Ultralight C tags (NTAG213/215/216)
✅ **NFC Tag Writing** - Write filament data to compatible NFC tags
✅ **Material Database** - Pre-loaded with 12 common filament types
✅ **Custom Materials** - Add your own filament profiles
✅ **Color Picker** - Advanced RGBA color selection with presets
✅ **Temperature Management** - Configure extruder and bed temperatures
✅ **Auto-Read Mode** - Automatically read tags when detected

## Requirements

- **iOS 16.0+**
- **iPhone 7 or newer** (NFC-capable device)
- **Xcode 15.0+** (for development)
- **Swift 5.9+**

## Supported Tags

- NTAG213 (144 bytes user memory)
- NTAG215 (504 bytes user memory)
- NTAG216 (888 bytes user memory)
- MIFARE Ultralight C compatible tags

## Installation

### Option 1: Xcode

1. Open `AceRFID.xcodeproj` in Xcode
2. Select your development team in **Signing & Capabilities**
3. Enable **Near Field Communication Tag Reading** capability
4. Add your Team ID to the entitlements
5. Build and run on your iPhone

### Option 2: TestFlight (Coming Soon)

The app will be available via TestFlight for beta testing.

## Setup

### Required Entitlements

The project requires the following entitlements:

```xml
<key>com.apple.developer.nfc.readersession.formats</key>
<array>
    <string>NDEF</string>
    <string>TAG</string>
</array>
```

### Info.plist Configuration

Already configured in `Info.plist`:

```xml
<key>NFCReaderUsageDescription</key>
<string>This app needs access to NFC to read and write RFID tags for 3D printer filament information.</string>
```

## Usage

### Reading a Tag

1. Open the app
2. Tap **"Read Tag"**
3. Hold your iPhone near the NFC tag
4. Tag data will be displayed and automatically populated

### Writing a Tag

1. Select material from the dropdown
2. Choose spool size (1 KG, 750 G, etc.)
3. Select color using the color picker
4. Tap **"Write Tag"**
5. Hold your iPhone near the NFC tag
6. Wait for success confirmation

### Adding Custom Materials

1. Tap the **"+"** button in the navigation bar
2. Fill in vendor, material type, and serial number
3. Adjust temperature settings as needed
4. Tap **"Add"**

## Project Structure

```
AceRFID/
├── Models/
│   ├── Filament.swift          # Material data model
│   └── NFCTagData.swift         # NFC tag structure
├── Services/
│   └── NFCManager.swift         # CoreNFC implementation
├── Views/
│   ├── MainView.swift           # Main UI
│   ├── ColorPickerView.swift    # Color selection
│   └── AddFilamentView.swift    # Add custom materials
├── Utils/
│   ├── ByteConverter.swift      # Byte conversion utilities
│   └── Constants.swift          # Material types & temps
└── AceRFIDApp.swift            # App entry point
```

## Technical Details

### NFC Tag Structure

The app writes data to MIFARE Ultralight C pages 4-36 (144 bytes total):

```
Page 4:    Header (0x7B, 0x00, 0x65, 0x00)
Pages 5-9:   SKU (20 bytes)
Pages 10-14: Brand (20 bytes)
Pages 15-18: Material Name (16 bytes)
Page 20:     Color ARGB (4 bytes)
Page 24:     Extruder Temp Min/Max (4 bytes)
Page 29:     Bed Temp Min/Max (4 bytes)
Page 30:     Diameter & Length (4 bytes)
Page 31:     Additional data (4 bytes)
```

### CoreNFC Commands

**Read Command (0x30):**
```swift
let command: [UInt8] = [0x30, pageNumber]
```

**Write Command (0xA2):**
```swift
let command: [UInt8] = [0xA2, pageNumber, byte1, byte2, byte3, byte4]
```

## Compatibility

This app produces tags compatible with:
- Anycubic Kobra 3
- Anycubic Kobra S1
- Other Anycubic 3D printers with ACE material system
- Android ACE RFID app
- Windows ACE RFID app
- Arduino/ESP32 ACE RFID readers

## Troubleshooting

### "NFC not available on this device"
- Ensure you're using iPhone 7 or newer
- NFC is not available on iPad or iPod Touch

### "Session error" when scanning
- Make sure the app is in the foreground
- iOS requires user interaction to start NFC scanning
- Try restarting the app if NFC becomes unresponsive

### Tag not detected
- Hold the iPhone's top edge near the tag
- Keep the device steady for 1-2 seconds
- Remove any metal cases or thick phone cases

### Write fails
- Some tags may be write-protected
- Ensure you're using NTAG213/215/216 compatible tags
- Try formatting the tag first (automatic on first write)

## Development

### Building from Source

```bash
git clone <repository>
cd iOS/AceRFID
open AceRFID.xcodeproj
```

### Dependencies

The project uses native SwiftUI and CoreNFC frameworks:
- **SwiftUI** - User interface
- **SwiftData** - Local database
- **CoreNFC** - NFC tag communication

No external dependencies or CocoaPods required.

## License

This project is part of the ACE-RFID open-source project.

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues.

## Links

- [Main ACE-RFID Project](../)
- [Android App](../Android/)
- [Windows App](../Windows/)
- [Arduino Implementation](../Arduino/)
- [Documentation](../docs/)
