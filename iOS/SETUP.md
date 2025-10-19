# ACE RFID iOS App - Setup Instructions

## Schnellstart

1. **Xcode öffnen:**
   ```bash
   open /Users/christianbraun/nextcloud/Projekte\ vibe\ coding/ace\ rfid\ mac/ACE-RFID/iOS/AceRFID/AceRFID.xcodeproj
   ```

2. **Development Team auswählen:**
   - Wähle das Target `AceRFID` im Project Navigator
   - Gehe zu **Signing & Capabilities**
   - Wähle dein **Team** aus dem Dropdown

3. **iPhone verbinden:**
   - Verbinde dein iPhone (7 oder neuer) mit dem Mac
   - Wähle dein iPhone als Build-Ziel aus

4. **Build & Run:**
   - Drücke `Cmd + R` oder klicke auf den Play-Button
   - Bei der ersten Installation musst du dem Developer Trust auf dem iPhone bestätigen:
     - **Settings → General → VPN & Device Management → Developer App → Trust**

## Anforderungen

### Hardware
- **iPhone 7 oder neuer** (NFC-fähig)
- **Mac** mit Xcode 15.0+
- **USB-Kabel** oder WiFi-Sync aktiviert

### Software
- **macOS Ventura 13.0+** oder neuer
- **Xcode 15.0+**
- **iOS 16.0+** auf dem iPhone
- **Apple Developer Account** (kostenlos für Entwicklung auf eigenem Gerät)

### NFC-Tags
- NTAG213 (empfohlen)
- NTAG215
- NTAG216
- MIFARE Ultralight C kompatibel

## Projektstruktur

```
iOS/AceRFID/
├── AceRFID.xcodeproj/          # Xcode Projekt
│   ├── project.pbxproj          # Projekt-Konfiguration
│   └── xcshareddata/
│       └── xcschemes/
│           └── AceRFID.xcscheme # Build Scheme
└── AceRFID/                     # Source Code
    ├── AceRFIDApp.swift         # App Entry Point
    ├── AceRFID.entitlements     # NFC Capabilities
    ├── Info.plist               # App-Konfiguration
    ├── Models/                  # Datenmodelle
    │   ├── Filament.swift
    │   └── NFCTagData.swift
    ├── Services/                # NFC-Manager
    │   └── NFCManager.swift
    ├── Views/                   # SwiftUI Views
    │   ├── MainView.swift
    │   ├── ColorPickerView.swift
    │   └── AddFilamentView.swift
    ├── Utils/                   # Utilities
    │   ├── ByteConverter.swift
    │   └── Constants.swift
    └── Resources/               # Assets
        └── Assets.xcassets
```

## Signing & Capabilities

### Automatisches Signing (empfohlen)

1. Öffne das Projekt in Xcode
2. Wähle Target **AceRFID**
3. Tab **Signing & Capabilities**
4. Aktiviere **Automatically manage signing**
5. Wähle dein **Team**
6. Bundle Identifier wird automatisch generiert

### NFC Capabilities (bereits konfiguriert)

Die folgenden Capabilities sind bereits in `AceRFID.entitlements` konfiguriert:

```xml
<key>com.apple.developer.nfc.readersession.formats</key>
<array>
    <string>NDEF</string>
    <string>TAG</string>
</array>
```

**Wichtig:** Du musst in deinem Apple Developer Account **Near Field Communication Tag Reading** aktivieren:
- Gehe zu [developer.apple.com](https://developer.apple.com)
- **Certificates, Identifiers & Profiles**
- Wähle deine App ID
- Aktiviere **Near Field Communication Tag Reading**

## Troubleshooting

### "Failed to create provisioning profile"
**Lösung:**
- Stelle sicher, dass du in Xcode angemeldet bist (Xcode → Settings → Accounts)
- Wähle ein gültiges Team aus
- Ändere den Bundle Identifier zu etwas Eindeutigem (z.B. `com.deinname.acerfid`)

### "NFC not available on this device"
**Lösung:**
- NFC ist nur auf iPhone 7 und neuer verfügbar
- Simulator unterstützt kein NFC
- Teste immer auf einem echten Gerät

### "App installiert, aber stürzt beim Start ab"
**Lösung:**
- Überprüfe die Console in Xcode für Fehlermeldungen
- Stelle sicher, dass iOS 16.0+ installiert ist
- Clean Build Folder: `Cmd + Shift + K`

### "Session error: reader session invalidation error first NDEF tag read"
**Lösung:**
- iOS hat bereits eine NFC-Session gestartet
- Starte die App neu
- Stelle sicher, dass keine andere App NFC verwendet

### Build-Fehler: "No such module 'SwiftData'"
**Lösung:**
- SwiftData erfordert iOS 17.0+ (ältere iOS-Versionen verwenden CoreData)
- Deployment Target auf iOS 17.0 setzen ODER
- Code auf CoreData umstellen für iOS 16 Support

## Code-Anpassungen für iOS 16

Falls du iOS 16 unterstützen möchtest, musst du SwiftData durch CoreData ersetzen:

### Option 1: iOS 17+ nur (einfacher)
In `project.pbxproj` ist bereits `IPHONEOS_DEPLOYMENT_TARGET = 16.0` gesetzt.
Ändere dies zu:
```
IPHONEOS_DEPLOYMENT_TARGET = 17.0;
```

### Option 2: CoreData für iOS 16 Support
Ersetze `@Model` mit CoreData Entities (komplexer, aber breiter Support)

## App-Features testen

### Tag Lesen
1. Öffne die App
2. Tippe auf **"Read Tag"**
3. Halte das iPhone an den NFC-Tag (obere Kante)
4. Warte auf die Bestätigung

### Tag Schreiben
1. Wähle ein Material aus der Liste
2. Wähle Farbe und Spulengewicht
3. Tippe auf **"Write Tag"**
4. Halte das iPhone an den Tag
5. Warte auf Erfolgsbestätigung (+ Vibration)

### Custom Material hinzufügen
1. Tippe auf **"+"** (oben rechts)
2. Fülle Vendor, Typ und Name aus
3. Passe Temperaturen an
4. Tippe auf **"Add"**

## Bekannte Limitierungen

- **NFC nur im Vordergrund:** iOS erlaubt NFC-Scanning nur wenn die App aktiv ist
- **Keine Background-Tags:** Im Gegensatz zu Android gibt es kein automatisches Tag-Reading im Hintergrund
- **iPhone nur:** NFC ist auf iPad/iPod Touch nicht verfügbar
- **CoreNFC Limitierung:** Maximale Session-Dauer ca. 60 Sekunden

## Performance-Optimierungen

### Schnelleres Schreiben
Die App schreibt 33 Pages (132 Bytes) sequenziell. Durchschnittliche Schreibzeit: **~2-3 Sekunden**

### Auto-Read deaktivieren
Wenn du nicht jedes Mal automatisch lesen möchtest:
- Deaktiviere **"Auto-read tags"** in der MainView

## Nächste Schritte

1. **App-Icon hinzufügen:**
   - Erstelle 1024×1024 PNG
   - Ziehe es in `Assets.xcassets/AppIcon.appiconset`

2. **TestFlight Beta:**
   - Archive erstellen: `Product → Archive`
   - Upload zu App Store Connect
   - Teile mit Beta-Testern

3. **App Store Release:**
   - Screenshots erstellen
   - App Store Metadata vorbereiten
   - Submit for Review

## Weitere Ressourcen

- [CoreNFC Documentation](https://developer.apple.com/documentation/corenfc)
- [SwiftData Documentation](https://developer.apple.com/documentation/swiftdata)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [ACE-RFID Main Project](../)

## Support

Bei Problemen:
1. Überprüfe die Xcode Console für Fehler
2. Teste auf echtem iPhone (nicht Simulator)
3. Öffne ein Issue im GitHub Repository
