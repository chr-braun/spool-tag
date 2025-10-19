# ACE RFID - macOS Application

Native macOS app for programming and managing RFID tags with **ACR122U USB NFC Reader**.

## Features

✅ **USB NFC Reader Support** - ACR122U via PCSC Framework
✅ **Native macOS App** - SwiftUI interface optimized for desktop
✅ **Automatic Card Detection** - Real-time polling for card presence
✅ **Tag Reading/Writing** - MIFARE Ultralight C (NTAG213/215/216)
✅ **Material Database** - 12 preset filaments + custom materials
✅ **Advanced Color Picker** - RGBA selection with presets
✅ **Desktop Workflow** - Larger screen, keyboard shortcuts
✅ **Shared Codebase** - Same models/utils as iOS app

## Requirements

### Hardware
- **Mac** (Intel or Apple Silicon)
- **ACR122U USB NFC Reader** (~20-30€)
- **NTAG213/215/216** compatible tags

### Software
- **macOS 13.0+** (Ventura or newer)
- **Xcode 15.0+**
- **Swift 5.9+**

## Installation

### Option 1: Build from Source

1. **Open Xcode Project:**
   ```bash
   open macOS/AceRFID-macOS/AceRFID-macOS.xcodeproj
   ```

2. **Select Development Team:**
   - Choose target `AceRFID-macOS`
   - **Signing & Capabilities** → Select your Team

3. **Build & Run:**
   - Press `Cmd + R`
   - App will launch on your Mac

### Option 2: Pre-built Binary (Coming Soon)

Download the `.dmg` from Releases and drag to Applications folder.

## Hardware Setup

### ACR122U Connection

1. **Connect USB Reader:**
   - Plug ACR122U into USB port
   - macOS will automatically detect it (no drivers needed)

2. **Verify Reader:**
   - Open Terminal
   - Run: `pcsctest` or `system_profiler SPUSBDataType`
   - Look for "ACR122U" in device list

3. **Launch App:**
   - Reader status will show green circle when connected

## Usage

### Reading a Tag

1. Place NFC tag on ACR122U reader
2. "Card Present" status will appear
3. Card UID will be displayed
4. Click **"Read Tag"**
5. Tag data populates automatically

### Writing a Tag

1. Select material from dropdown
2. Choose color (click color square)
3. Select spool size (1 KG, 750 G, etc.)
4. Place tag on reader
5. Click **"Write Tag"**
6. Wait for success message + beep

### Adding Custom Materials

1. Click **"+"** in toolbar
2. Fill in vendor, type, and serial
3. Set temperature ranges
4. Click **"Add"**

## Project Structure

```
macOS/AceRFID-macOS/
├── AceRFID-macOS/
│   ├── AceRFIDApp.swift          # App entry point
│   ├── Models/                    # Shared with iOS
│   │   ├── Filament.swift
│   │   └── NFCTagData.swift
│   ├── Services/
│   │   ├── PCSCWrapper.swift     # Low-level PCSC API
│   │   └── ReaderManager.swift   # High-level reader logic
│   ├── Views/
│   │   ├── MainView.swift        # Main window UI
│   │   ├── ColorPickerView.swift
│   │   └── AddFilamentView.swift
│   └── Utils/                     # Shared with iOS
│       ├── ByteConverter.swift
│       └── Constants.swift
└── README.md
```

## Technical Details

### PCSC Framework

The app uses macOS's built-in **PCSC (PC/SC Smart Card)** framework to communicate with the ACR122U reader.

**Key Components:**

```swift
// Establish context
SCardEstablishContext()

// List readers
SCardListReaders()

// Connect to card
SCardConnect()

// Send APDU commands
SCardTransmit()
```

### APDU Commands

**Read Block (16 bytes):**
```
FF B0 00 [page] 10
```

**Write Page (4 bytes):**
```
FF D6 00 [page] 04 [byte1] [byte2] [byte3] [byte4]
```

### Tag Structure (Identical to iOS/Windows/Android)

```
Page 4:      Header (0x7B, 0x00, 0x65, 0x00)
Pages 5-9:   SKU (20 bytes)
Pages 10-14: Brand (20 bytes)
Pages 15-18: Material Name (16 bytes)
Page 20:     ARGB Color (4 bytes)
Page 24:     Extruder Temps (4 bytes)
Page 29:     Bed Temps (4 bytes)
Page 30:     Diameter & Length (4 bytes)
```

## Compatibility

✅ **100% compatible** with:
- iOS ACE-RFID App
- Windows ACE-RFID App
- Android ACE-RFID App
- Arduino/ESP32 ACE-RFID Reader
- Anycubic Kobra 3 / S1 Printers

## Troubleshooting

### "No readers found"

**Solutions:**
- Unplug and replug ACR122U
- Check USB cable
- Verify in Terminal: `pcsctest` or `system_profiler SPUSBDataType`
- Restart app

### "No card present" (card is on reader)

**Solutions:**
- Remove and replace card
- Clean reader surface
- Ensure tag is compatible (NTAG213/215/216)
- Check tag isn't damaged

### "Failed to read/write tag"

**Solutions:**
- Tag might be write-protected
- Try formatting the tag first
- Ensure tag has enough memory (NTAG213 minimum)
- Replace damaged tags

### App won't launch

**Solutions:**
- Check macOS version (13.0+ required)
- Verify Xcode build settings
- Clean build: `Cmd + Shift + K`

## Advantages over iOS App

| Feature | iOS | macOS |
|---------|-----|-------|
| **Screen Size** | 6.1" | 13-27" ✅ |
| **Hardware** | iPhone only | Any Mac ✅ |
| **Multi-tasking** | Limited | Full desktop ✅ |
| **Reader** | Built-in NFC | USB ACR122U |
| **Portability** | ✅ Mobile | Desktop |
| **Cost** | iPhone 7+ required | Mac + $25 reader |

## Development

### Building from Source

```bash
git clone <repository>
cd macOS/AceRFID-macOS
open AceRFID-macOS.xcodeproj
```

### Dependencies

- **SwiftUI** - UI framework
- **SwiftData** - Local database
- **PCSC.framework** - Built into macOS (no installation needed)

**No external dependencies or package managers required.**

### Code Sharing with iOS

The following files are **shared** between iOS and macOS:
- `Filament.swift` - Material data model
- `NFCTagData.swift` - Tag structure
- `ByteConverter.swift` - Byte utilities
- `Constants.swift` - Material types & temps
- `ColorPickerView.swift` - Color picker UI
- `AddFilamentView.swift` - Add material UI

## Keyboard Shortcuts

- `Cmd + N` - Add new material
- `Cmd + R` - Read tag
- `Cmd + W` - Write tag
- `Cmd + Q` - Quit app

## Performance

- **Read Time:** ~500ms
- **Write Time:** ~2-3 seconds (33 pages)
- **Card Detection:** 1 second polling interval

## Known Limitations

- **macOS only** - No Windows/Linux support (use Windows C# app instead)
- **USB Required** - ACR122U must be connected
- **No Background Operation** - App must be running

## Future Enhancements

- [ ] Batch tag writing
- [ ] Import/export material database
- [ ] Tag history/logging
- [ ] Custom tag templates
- [ ] Menu bar app mode

## License

This project is part of the ACE-RFID open-source project.

## Links

- [Main ACE-RFID Project](../)
- [iOS App](../iOS/)
- [Windows App](../Windows/)
- [Android App](../Android/)
- [Arduino Implementation](../Arduino/)

## Support

For issues or questions:
1. Check Terminal for PCSC errors
2. Verify ACR122U is detected by macOS
3. Test with official PCSC tools
4. Open GitHub issue with logs
