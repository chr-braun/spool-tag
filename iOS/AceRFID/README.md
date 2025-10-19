# Spool Tag

**Universal NFC tag manager for 3D printer filament spools**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![iOS](https://img.shields.io/badge/iOS-17.0+-blue.svg)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)](https://swift.org)

![Spool Tag Screenshot](./docs/screenshot.png)

---

## 📱 Overview

**Spool Tag** is a free, open-source iOS app for reading and writing NFC tags attached to 3D printer filament spools. Manage your filament inventory with ease - store material type, color, temperature settings, and spool weight directly on NFC tags.

### ✨ Key Features

- 📡 **NFC Tag Support**: Read/Write MIFARE Ultralight C and NTAG213/215/216 tags
- 🎨 **Advanced Color Picker**: HSB gradient selector with 35 preset colors
- 🌡️ **Temperature Profiles**: Pre-configured settings for 12+ filament types
- 🏷️ **Custom Filaments**: Add your own materials with custom temperatures
- 🔒 **Privacy First**: All data stays on your device - no cloud, no tracking
- 🎯 **Universal Compatibility**: Works with any manufacturer's NFC-enabled spools
- 🐛 **Debug Mode**: Test without physical NFC tags

### Supported Filament Types

PLA • PLA+ • PLA Silk • PLA Matte • PLA Marble • PLA Glow • PLA High Speed • PETG • ABS • ASA • TPU • Nylon (PA) • Polycarbonate • and more...

---

## 📸 Screenshots

| Main Screen | Color Picker | About Screen |
|------------|--------------|--------------|
| ![Main](./docs/main.png) | ![Color](./docs/color.png) | ![About](./docs/about.png) |

---

## 🚀 Getting Started

### Requirements

- **iOS 17.0+** (SwiftData requirement)
- **Xcode 15.0+** for development
- **iPhone 7 or newer** (NFC hardware required for tag operations)
- **Apple Developer Account** (paid, $99/yr) for NFC entitlements

### Installation

#### Option 1: Build from Source

```bash
# Clone the repository
git clone https://github.com/[your-username]/spool-tag.git
cd spool-tag

# Open in Xcode
open AceRFID.xcodeproj

# Select your development team in Signing & Capabilities
# Build and run (⌘ + R)
```

#### Option 2: TestFlight (Coming Soon)

TestFlight beta will be available once we reach a stable release.

---

## 🛠️ Development

### Project Structure

```
AceRFID/
├── Models/
│   ├── Filament.swift           # SwiftData model for filament types
│   └── NFCTagData.swift          # NFC tag data structure (144 bytes)
├── Services/
│   └── NFCManager.swift          # NFC read/write operations
├── Views/
│   ├── MainView.swift            # Primary interface
│   ├── AboutView.swift           # Legal & licenses
│   ├── ColorPickerView.swift    # Advanced color selection
│   └── AddFilamentView.swift    # Custom filament form
└── Utils/
    ├── ByteConverter.swift       # Binary data utilities
    └── Constants.swift           # App constants
```

### Tech Stack

- **SwiftUI**: Modern declarative UI framework
- **SwiftData**: iOS 17+ data persistence
- **CoreNFC**: NFC tag communication
- **UIKit**: System integration and haptics
- **No third-party dependencies!** 100% native code

### Debug Mode

For development without NFC hardware:

1. Tap the 🐞 (ladybug) icon in the top-left corner
2. Debug mode simulates NFC operations with in-memory storage
3. Fake tag UID: `04:A1:B2:C3:D4:E5:F6`

---

## 🔐 Privacy & Security

**We collect ZERO data.** Everything happens on your device:

- ✅ No analytics or tracking
- ✅ No cloud storage or backups
- ✅ No internet connection required
- ✅ NFC data never leaves your device
- ✅ Open source - audit the code yourself

See [PRIVACY.md](PRIVACY.md) for full details.

---

## 📜 License

This project is licensed under the **MIT License** - see [LICENSE](LICENSE) for details.

```
Copyright (c) 2025 Christian Braun

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software... [see LICENSE file for full text]
```

---

## 🙏 Acknowledgments

### Apple Frameworks

Built with:
- [SwiftUI](https://developer.apple.com/xcode/swiftui/) - UI framework
- [SwiftData](https://developer.apple.com/xcode/swiftdata/) - Data persistence
- [CoreNFC](https://developer.apple.com/documentation/corenfc) - NFC communication
- [SF Symbols](https://developer.apple.com/sf-symbols/) - Interface icons

See [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md) for complete attribution.

### Community

- Inspired by the **3D printing community**
- Temperature ranges based on community best practices
- NFC protocol documentation by **NXP Semiconductors**

### Development

- AI-assisted development with **Claude** by Anthropic
- Code generation, architecture design, and optimization

---

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines

- Follow Apple's Swift style guide
- Write clear commit messages
- Test on physical hardware when possible
- Update documentation for new features

---

## 🐛 Bug Reports & Feature Requests

Found a bug or have an idea?

- **GitHub Issues**: [https://github.com/[your-username]/spool-tag/issues](https://github.com/[your-username]/spool-tag/issues)
- **Discussions**: [https://github.com/[your-username]/spool-tag/discussions](https://github.com/[your-username]/spool-tag/discussions)

---

## ❓ FAQ

### Why does this require a paid Apple Developer account?

Apple restricts NFC Tag reading/writing to paid developer accounts only. The Personal Team (free) does not support the NFC entitlements required by this app.

### Which NFC tags are compatible?

- ✅ MIFARE Ultralight C
- ✅ NTAG213 (144 bytes usable)
- ✅ NTAG215 (504 bytes usable, we use 144)
- ✅ NTAG216 (888 bytes usable, we use 144)
- ❌ MIFARE Classic (different protocol)

### Can I use this with [Brand X] filament spools?

**Yes!** Spool Tag is manufacturer-agnostic. It works with any NFC-enabled spool from any brand. We include preset profiles for common materials, but you can add custom filaments for any manufacturer.

### Does this work with Bambu Lab AMS?

Currently, the app reads/writes standard NFC tags. Bambu Lab's AMS protocol is proprietary. You can still use physical NFC tags on your spools alongside the AMS system.

### Is my data synced to iCloud?

No. All data is stored locally using SwiftData. The only way data leaves your device is through iOS device backups (which you can disable in Settings).

---

## 🗺️ Roadmap

- [ ] TestFlight beta release
- [ ] App Store submission
- [ ] iPad optimization
- [ ] Dark/Light theme toggle
- [ ] Export/Import filament database
- [ ] NFC tag history tracking
- [ ] Multi-language support
- [ ] Widget support

---

## 📞 Contact

- **GitHub**: [@[your-username]](https://github.com/[your-username])
- **Issues**: [Report a bug](https://github.com/[your-username]/spool-tag/issues)
- **Discussions**: [Community forum](https://github.com/[your-username]/spool-tag/discussions)

---

## ⚖️ Legal Disclaimer

This software is provided "as is" without warranty of any kind. The developers are not affiliated with:
- Apple Inc.
- NXP Semiconductors
- Any 3D printer manufacturers
- Any filament manufacturers

All trademarks are property of their respective owners.

---

## 💙 Support the Project

If you find this app useful:

- ⭐ Star this repository
- 🐛 Report bugs and issues
- 💡 Suggest new features
- 🔀 Submit pull requests
- 📢 Share with the 3D printing community

---

**Made with ❤️ for the 3D printing community**

*Open Source • Privacy First • No Tracking*
