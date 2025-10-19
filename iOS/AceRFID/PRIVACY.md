# Privacy Policy for ACE RFID

**Last Updated:** October 19, 2025

## Introduction

ACE RFID ("we", "our", or "the app") is committed to protecting your privacy. This Privacy Policy explains how we handle data when you use our iOS application.

## Data Collection

**We do NOT collect, store, or transmit any personal data.**

ACE RFID is a fully offline application that operates entirely on your device. Specifically:

### What We DON'T Collect:
- ❌ Personal identification information
- ❌ Usage analytics or tracking data
- ❌ Crash reports or diagnostic data
- ❌ Location data
- ❌ Device information
- ❌ NFC tag data (beyond local device storage)
- ❌ Any data shared with third parties

### What Happens On Your Device:
- ✅ All filament data is stored locally using SwiftData (iOS native storage)
- ✅ NFC tag reading/writing happens directly between your device and the physical tag
- ✅ No internet connection is required or used
- ✅ All data remains on your device

## NFC Usage

The app requires NFC (Near Field Communication) permission to:
- Read RFID tags attached to 3D printer filament spools
- Write filament information to RFID tags

**Important:** NFC data is only read/written when you explicitly initiate a scan. The app does not monitor or scan tags in the background.

## Data Storage

All application data is stored locally on your iOS device using:
- **SwiftData** (Apple's native data persistence framework)
- **iOS Keychain** (for secure app settings, if applicable)

This data is:
- Never transmitted to external servers
- Not backed up to iCloud (unless you enable iOS device backups)
- Deleted when you uninstall the app

## Third-Party Services

**We use NO third-party services, SDKs, or analytics frameworks.**

The app is built exclusively with native Apple frameworks:
- SwiftUI (User Interface)
- SwiftData (Data Persistence)
- CoreNFC (NFC Communication)
- UIKit (System Integration)

## Children's Privacy

ACE RFID does not collect any data from anyone, including children under the age of 13.

## Changes to This Privacy Policy

We may update this Privacy Policy from time to time. Changes will be reflected in the app and on our GitHub repository with an updated "Last Updated" date.

## Your Rights

Since we don't collect any data, there is no personal data to:
- Access
- Correct
- Delete
- Export

However, you can always:
- Delete the app to remove all local data
- Disable NFC permissions in iOS Settings

## Contact

If you have questions about this Privacy Policy, please contact:

- **GitHub:** [Your GitHub Repository URL - to be added]
- **Email:** [Your Contact Email - optional]

## Open Source

ACE RFID is open-source software. You can review the complete source code to verify our privacy claims:

**GitHub Repository:** [https://github.com/[your-username]/ace-rfid-ios]

## Legal Basis

This app operates under the principle of **data minimization** and **privacy by design**. We have no legal basis to process your data because we don't process any data.

---

**Summary:** ACE RFID is a privacy-first application. We don't collect, store, or share any of your data. Everything stays on your device.
