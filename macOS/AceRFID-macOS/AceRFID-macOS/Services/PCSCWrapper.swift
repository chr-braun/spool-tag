//
//  PCSCWrapper.swift
//  AceRFID-macOS
//
//  PCSC Framework wrapper for ACR122U USB NFC reader
//  Provides low-level communication with MIFARE Ultralight C tags
//

import Foundation
import PCSC

class PCSCWrapper: ObservableObject {

    // MARK: - Published Properties

    @Published var isReaderConnected = false
    @Published var readerName: String = ""
    @Published var cardUID: String = ""
    @Published var lastError: String?

    // MARK: - Private Properties

    private var context: SCARDCONTEXT = 0
    private var card: SCARDHANDLE = 0
    private var activeProtocol: DWORD = 0

    // MARK: - Reader Management

    /// Initialize PCSC context and detect readers
    func initialize() -> Bool {
        var rv = SCardEstablishContext(DWORD(SCARD_SCOPE_SYSTEM), nil, nil, &context)

        guard rv == SCARD_S_SUCCESS else {
            lastError = "Failed to establish context: \(pcscErrorString(rv))"
            return false
        }

        return listReaders()
    }

    /// List available PCSC readers
    private func listReaders() -> Bool {
        var readersSize: DWORD = 0

        // Get required buffer size
        var rv = SCardListReaders(context, nil, nil, &readersSize)

        guard rv == SCARD_S_SUCCESS else {
            lastError = "No readers found"
            isReaderConnected = false
            return false
        }

        // Allocate buffer and get reader names
        var readersBuffer = [CChar](repeating: 0, count: Int(readersSize))
        rv = SCardListReaders(context, nil, &readersBuffer, &readersSize)

        guard rv == SCARD_S_SUCCESS else {
            lastError = "Failed to list readers"
            isReaderConnected = false
            return false
        }

        // Parse reader names (multi-string format)
        let readersList = String(cString: readersBuffer)
        let readers = readersList.components(separatedBy: "\0").filter { !$0.isEmpty }

        if let firstReader = readers.first {
            readerName = firstReader
            isReaderConnected = true
            return true
        }

        isReaderConnected = false
        return false
    }

    /// Connect to card on reader
    func connectCard() -> Bool {
        guard isReaderConnected else {
            lastError = "No reader connected"
            return false
        }

        let rv = SCardConnect(
            context,
            readerName,
            DWORD(SCARD_SHARE_SHARED),
            DWORD(SCARD_PROTOCOL_T0 | SCARD_PROTOCOL_T1),
            &card,
            &activeProtocol
        )

        guard rv == SCARD_S_SUCCESS else {
            lastError = "No card present or connection failed: \(pcscErrorString(rv))"
            return false
        }

        // Get card UID
        if let uid = getCardUID() {
            cardUID = uid
            return true
        }

        return false
    }

    /// Disconnect from card
    func disconnectCard() {
        if card != 0 {
            SCardDisconnect(card, DWORD(SCARD_LEAVE_CARD))
            card = 0
        }
    }

    /// Release PCSC context
    func cleanup() {
        disconnectCard()
        if context != 0 {
            SCardReleaseContext(context)
            context = 0
        }
    }

    // MARK: - Card Communication

    /// Get card UID
    private func getCardUID() -> String? {
        // APDU command to get UID: FF CA 00 00 00
        let command: [UInt8] = [0xFF, 0xCA, 0x00, 0x00, 0x00]

        guard let response = transmit(command: command) else {
            return nil
        }

        // Remove status bytes (90 00)
        let uidBytes = response.dropLast(2)
        return uidBytes.map { String(format: "%02X", $0) }.joined(separator: " ")
    }

    /// Read a 4-page block (16 bytes) from MIFARE Ultralight C
    func readBlock(page: UInt8) -> [UInt8]? {
        // MIFARE Read command: FF B0 00 [page] 10 (read 16 bytes)
        let command: [UInt8] = [0xFF, 0xB0, 0x00, page, 0x10]

        guard let response = transmit(command: command) else {
            return nil
        }

        // Check status bytes (should be 90 00)
        guard response.count >= 2,
              response[response.count - 2] == 0x90,
              response[response.count - 1] == 0x00 else {
            lastError = "Read failed: Invalid response"
            return nil
        }

        // Return data without status bytes
        return Array(response.dropLast(2))
    }

    /// Write a single page (4 bytes) to MIFARE Ultralight C
    func writePage(page: UInt8, data: [UInt8]) -> Bool {
        guard data.count == 4 else {
            lastError = "Invalid data length (must be 4 bytes)"
            return false
        }

        // MIFARE Write command: FF D6 00 [page] 04 [4 bytes]
        var command: [UInt8] = [0xFF, 0xD6, 0x00, page, 0x04]
        command.append(contentsOf: data)

        guard let response = transmit(command: command) else {
            return false
        }

        // Check status bytes (should be 90 00)
        guard response.count == 2,
              response[0] == 0x90,
              response[1] == 0x00 else {
            lastError = "Write failed: Invalid response"
            return false
        }

        return true
    }

    /// Load authentication key (for protected pages)
    func loadKey(key: [UInt8]) -> Bool {
        guard key.count == 16 else {
            lastError = "Invalid key length (must be 16 bytes)"
            return false
        }

        // Load key command: FF 82 00 00 10 [16 bytes]
        var command: [UInt8] = [0xFF, 0x82, 0x00, 0x00, 0x10]
        command.append(contentsOf: key)

        guard let response = transmit(command: command) else {
            return false
        }

        guard response.count == 2, response[0] == 0x90, response[1] == 0x00 else {
            lastError = "Load key failed"
            return false
        }

        return true
    }

    // MARK: - Low-Level Communication

    /// Transmit APDU command to card
    private func transmit(command: [UInt8]) -> [UInt8]? {
        guard card != 0 else {
            lastError = "No card connected"
            return nil
        }

        var sendPci = SCARD_IO_REQUEST(dwProtocol: activeProtocol, cbPciLength: UInt32(MemoryLayout<SCARD_IO_REQUEST>.size))
        var recvBuffer = [UInt8](repeating: 0, count: 256)
        var recvLength: DWORD = 256

        let rv = SCardTransmit(
            card,
            &sendPci,
            command,
            DWORD(command.count),
            nil,
            &recvBuffer,
            &recvLength
        )

        guard rv == SCARD_S_SUCCESS else {
            lastError = "Transmit failed: \(pcscErrorString(rv))"
            return nil
        }

        return Array(recvBuffer.prefix(Int(recvLength)))
    }

    // MARK: - Helper Methods

    /// Convert PCSC error code to string
    private func pcscErrorString(_ code: Int32) -> String {
        switch UInt32(code) {
        case SCARD_S_SUCCESS:
            return "Success"
        case SCARD_E_NO_READERS_AVAILABLE:
            return "No readers available"
        case SCARD_E_NO_SMARTCARD:
            return "No card present"
        case SCARD_W_REMOVED_CARD:
            return "Card removed"
        case SCARD_E_TIMEOUT:
            return "Timeout"
        default:
            return "Error code: 0x\(String(format: "%08X", code))"
        }
    }
}

// MARK: - High-Level Tag Operations

extension PCSCWrapper {

    /// Read entire tag data (pages 4-36, 144 bytes)
    func readTagData() -> [UInt8]? {
        var data = [UInt8]()

        // Read pages 4-36 (33 pages, but read in blocks of 4)
        for page in stride(from: 4, through: 36, by: 4) {
            guard let block = readBlock(page: UInt8(page)) else {
                lastError = "Failed to read page \(page)"
                return nil
            }
            data.append(contentsOf: block)
        }

        // Return first 144 bytes (actual user data)
        return Array(data.prefix(144))
    }

    /// Write entire tag data (pages 4-36, 144 bytes)
    func writeTagData(_ data: [UInt8]) -> Bool {
        guard data.count == 144 else {
            lastError = "Invalid data length (must be 144 bytes)"
            return false
        }

        // Write pages 4-36 (33 pages)
        for pageIndex in 0..<36 {
            let page = pageIndex + 4
            let offset = pageIndex * 4

            guard offset + 4 <= data.count else { break }

            let pageData = Array(data[offset..<offset+4])

            guard writePage(page: UInt8(page), data: pageData) else {
                lastError = "Failed to write page \(page)"
                return false
            }
        }

        return true
    }

    /// Format tag (write capability container)
    func formatTag() -> Bool {
        // Write page 2: Lock bytes (00 00 00 00)
        guard writePage(page: 2, data: [0x00, 0x00, 0x00, 0x00]) else {
            return false
        }

        // Write page 3: CC bytes for NTAG213 (E1 10 12 00)
        guard writePage(page: 3, data: [0xE1, 0x10, 0x12, 0x00]) else {
            return false
        }

        return true
    }
}
