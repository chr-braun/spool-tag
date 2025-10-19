//
//  NFCManager.swift
//  AceRFID
//
//  NFC Manager for reading and writing MIFARE Ultralight C tags
//  Implements CoreNFC with NTAG213/215/216 support
//

import Foundation
import CoreNFC
import UIKit

class NFCManager: NSObject, ObservableObject {

    // MARK: - Published Properties

    @Published var isReading = false
    @Published var isWriting = false
    @Published var tagUID: String = ""
    @Published var tagType: String = ""
    @Published var lastMessage: String = ""
    @Published var tagData: NFCTagData?

    // MARK: - Debug Mode

    /// Enable debug mode to simulate NFC operations without real hardware
    /// Useful for development with Personal Team (no NFC entitlements)
    @Published var debugMode = true

    // MARK: - Private Properties

    private var session: NFCTagReaderSession?
    private var dataToWrite: NFCTagData?
    private var debugStorage: [UInt8] = Array(repeating: 0, count: 144)

    // MARK: - Tag Reading

    func readTag() {
        // Debug mode: simulate NFC read
        if debugMode {
            simulateReadTag()
            return
        }

        guard NFCNDEFReaderSession.readingAvailable else {
            lastMessage = "NFC not available on this device"
            return
        }

        session = NFCTagReaderSession(pollingOption: .iso14443, delegate: self)
        session?.alertMessage = "Hold your iPhone near the RFID tag"
        session?.begin()
        isReading = true
    }

    // MARK: - Tag Writing

    func writeTag(data: NFCTagData) {
        // Debug mode: simulate NFC write
        if debugMode {
            simulateWriteTag(data: data)
            return
        }

        guard NFCNDEFReaderSession.readingAvailable else {
            lastMessage = "NFC not available on this device"
            return
        }

        dataToWrite = data
        session = NFCTagReaderSession(pollingOption: .iso14443, delegate: self)
        session?.alertMessage = "Hold your iPhone near the RFID tag to write"
        session?.begin()
        isWriting = true
    }

    // MARK: - Debug Mode Simulation

    private func simulateReadTag() {
        isReading = true

        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }

            // Generate fake UID
            self.tagUID = "04:A1:B2:C3:D4:E5:F6"
            self.tagType = "NTAG215 (DEBUG)"

            // Try to parse stored data
            if ByteConverter.isValidTagData(self.debugStorage) {
                if let parsedData = NFCTagData.fromBytes(self.debugStorage) {
                    self.tagData = parsedData
                    self.lastMessage = "✓ Debug: Tag read - \(parsedData.materialName)"
                } else {
                    self.lastMessage = "⚠ Debug: Empty tag"
                }
            } else {
                self.lastMessage = "⚠ Debug: Empty tag (no data written yet)"
            }

            // Haptic feedback
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)

            self.isReading = false
        }
    }

    private func simulateWriteTag(data: NFCTagData) {
        isWriting = true

        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            guard let self = self else { return }

            // Generate fake UID
            self.tagUID = "04:A1:B2:C3:D4:E5:F6"
            self.tagType = "NTAG215 (DEBUG)"

            // Store data in debug storage
            self.debugStorage = data.toBytes()
            self.lastMessage = "✓ Debug: Tag written - \(data.materialName)"

            // Haptic feedback
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)

            self.isWriting = false
        }
    }

    // MARK: - Helper Methods

    private func detectTagType(_ tag: NFCMiFareTag) async -> Int {
        // Probe page 50 and 150 to detect NTAG type
        if await probePage(tag, page: 50) {
            if await probePage(tag, page: 150) {
                return 216  // NTAG216
            } else {
                return 215  // NTAG215
            }
        } else {
            return 213  // NTAG213
        }
    }

    private func probePage(_ tag: NFCMiFareTag, page: UInt8) async -> Bool {
        do {
            let command: [UInt8] = [0x30, page]  // Read command
            let response = try await tag.sendMiFareCommand(commandPacket: Data(command))
            return response.count == 16
        } catch {
            return false
        }
    }

    private func readTagData(_ tag: NFCMiFareTag) async throws -> [UInt8] {
        var data = [UInt8]()

        // Read pages 4-36 (33 pages × 4 bytes = 132 bytes, but we read 144 for alignment)
        for page in stride(from: 4, through: 36, by: 4) {
            let command: [UInt8] = [0x30, UInt8(page)]  // Read 4 pages (16 bytes)
            let response = try await tag.sendMiFareCommand(commandPacket: Data(command))
            data.append(contentsOf: response)
        }

        return Array(data.prefix(144))
    }

    private func writeTagData(_ tag: NFCMiFareTag, data: [UInt8]) async throws {
        // First, try to write a test page to check if tag is writable
        do {
            try await writePage(tag, page: 4, data: [0x7B, 0x00, 0x65, 0x00])
        } catch {
            // Tag might need formatting
            try await formatTag(tag)
        }

        // Write data in 4-byte pages
        for pageIndex in 0..<36 {
            let page = pageIndex + 4  // Start from page 4
            let offset = pageIndex * 4

            if offset + 4 <= data.count {
                let pageData = Array(data[offset..<offset+4])
                try await writePage(tag, page: UInt8(page), data: pageData)
            }
        }
    }

    private func writePage(_ tag: NFCMiFareTag, page: UInt8, data: [UInt8]) async throws {
        guard data.count == 4 else {
            throw NFCError.invalidData
        }

        var command: [UInt8] = [0xA2, page]  // Write command
        command.append(contentsOf: data)

        _ = try await tag.sendMiFareCommand(commandPacket: Data(command))
    }

    private func formatTag(_ tag: NFCMiFareTag) async throws {
        let tagType = await detectTagType(tag)

        let ccBytes: [UInt8]
        switch tagType {
        case 216:
            ccBytes = [0xE1, 0x10, 0x6D, 0x00]
        case 215:
            ccBytes = [0xE1, 0x10, 0x3E, 0x00]
        default:
            ccBytes = [0xE1, 0x10, 0x12, 0x00]
        }

        // Format capability container
        try await writePage(tag, page: 2, data: [0x00, 0x00, 0x00, 0x00])
        try await writePage(tag, page: 3, data: ccBytes)
    }
}

// MARK: - NFCTagReaderSessionDelegate

extension NFCManager: NFCTagReaderSessionDelegate {

    func tagReaderSessionDidBecomeActive(_ session: NFCTagReaderSession) {
        // Session is ready
    }

    func tagReaderSession(_ session: NFCTagReaderSession, didInvalidateWithError error: Error) {
        isReading = false
        isWriting = false

        if let nfcError = error as? NFCReaderError {
            if nfcError.code != .readerSessionInvalidationErrorUserCanceled {
                lastMessage = "Session error: \(nfcError.localizedDescription)"
            }
        }
    }

    func tagReaderSession(_ session: NFCTagReaderSession, didDetect tags: [NFCTag]) {
        guard let tag = tags.first else { return }

        session.connect(to: tag) { [weak self] error in
            guard let self = self else { return }

            if let error = error {
                session.invalidate(errorMessage: "Connection error: \(error.localizedDescription)")
                return
            }

            Task {
                await self.handleTag(tag, session: session)
            }
        }
    }

    @MainActor
    private func handleTag(_ tag: NFCTag, session: NFCTagReaderSession) async {
        guard case let .miFare(mifareTag) = tag else {
            session.invalidate(errorMessage: "Invalid tag type")
            return
        }

        // Get tag UID
        let uid = mifareTag.identifier
        tagUID = ByteConverter.bytesToHex(Array(uid), withSpaces: true)

        // Detect tag type
        let detectedType = await detectTagType(mifareTag)
        tagType = "NTAG\(detectedType)"

        do {
            if isWriting, let dataToWrite = dataToWrite {
                // Write mode
                let bytes = dataToWrite.toBytes()
                try await writeTagData(mifareTag, data: bytes)

                session.alertMessage = "✓ Data written successfully"
                lastMessage = "Tag written successfully"

                // Vibrate on success
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)

            } else if isReading {
                // Read mode
                let data = try await readTagData(mifareTag)

                if let parsedData = NFCTagData.fromBytes(data) {
                    tagData = parsedData
                    session.alertMessage = "✓ Tag read successfully"
                    lastMessage = "Tag read: \(parsedData.materialName)"
                } else {
                    session.alertMessage = "Empty or unknown tag"
                    lastMessage = "Empty or unknown tag"
                }
            }

            session.invalidate()

        } catch {
            session.invalidate(errorMessage: "Error: \(error.localizedDescription)")
            lastMessage = "Error: \(error.localizedDescription)"
        }

        isReading = false
        isWriting = false
        self.dataToWrite = nil
    }
}

// MARK: - NFCError

enum NFCError: Error {
    case invalidData
    case tagNotFound
    case unsupportedTag
    case writeError
}
