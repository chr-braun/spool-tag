//
//  ReaderManager.swift
//  AceRFID-macOS
//
//  High-level manager for ACR122U NFC reader operations
//  Bridges PCSC wrapper with SwiftUI app logic
//

import Foundation
import Combine
import AppKit

class ReaderManager: ObservableObject {

    // MARK: - Published Properties

    @Published var isReaderConnected = false
    @Published var isCardPresent = false
    @Published var readerName: String = ""
    @Published var cardUID: String = ""
    @Published var tagData: NFCTagData?
    @Published var statusMessage: String = "Connect reader..."
    @Published var lastError: String?

    // MARK: - Private Properties

    private let pcsc = PCSCWrapper()
    private var pollTimer: Timer?
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initialization

    init() {
        setupBindings()
    }

    private func setupBindings() {
        pcsc.$isReaderConnected
            .receive(on: DispatchQueue.main)
            .sink { [weak self] connected in
                self?.isReaderConnected = connected
                if connected {
                    self?.statusMessage = "Reader connected"
                } else {
                    self?.statusMessage = "No reader found"
                }
            }
            .store(in: &cancellables)

        pcsc.$readerName
            .receive(on: DispatchQueue.main)
            .assign(to: &$readerName)

        pcsc.$cardUID
            .receive(on: DispatchQueue.main)
            .sink { [weak self] uid in
                self?.cardUID = uid
                self?.isCardPresent = !uid.isEmpty
            }
            .store(in: &cancellables)

        pcsc.$lastError
            .receive(on: DispatchQueue.main)
            .assign(to: &$lastError)
    }

    // MARK: - Reader Control

    /// Initialize reader and start polling
    func startReader() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            if self.pcsc.initialize() {
                DispatchQueue.main.async {
                    self.startPolling()
                }
            }
        }
    }

    /// Stop reader and cleanup
    func stopReader() {
        stopPolling()
        pcsc.cleanup()
        isCardPresent = false
        cardUID = ""
    }

    /// Start polling for cards
    private func startPolling() {
        pollTimer?.invalidate()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.pollCard()
        }
    }

    /// Stop polling
    private func stopPolling() {
        pollTimer?.invalidate()
        pollTimer = nil
    }

    /// Poll for card presence
    private func pollCard() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            if self.pcsc.connectCard() {
                // Card connected
            } else {
                DispatchQueue.main.async {
                    if self.isCardPresent {
                        self.isCardPresent = false
                        self.cardUID = ""
                        self.statusMessage = "Card removed"
                    }
                }
                self.pcsc.disconnectCard()
            }
        }
    }

    // MARK: - Tag Operations

    /// Read tag data
    func readTag(completion: @escaping (Bool) -> Void) {
        guard isCardPresent else {
            statusMessage = "No card present"
            completion(false)
            return
        }

        statusMessage = "Reading tag..."

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else {
                completion(false)
                return
            }

            guard let data = self.pcsc.readTagData() else {
                DispatchQueue.main.async {
                    self.statusMessage = "Failed to read tag"
                    completion(false)
                }
                return
            }

            if let parsedData = NFCTagData.fromBytes(data) {
                DispatchQueue.main.async {
                    self.tagData = parsedData
                    self.statusMessage = "Tag read successfully: \(parsedData.materialName)"
                    completion(true)

                    // Play success sound
                    NSSound.beep()
                }
            } else {
                DispatchQueue.main.async {
                    self.statusMessage = "Empty or invalid tag"
                    completion(false)
                }
            }
        }
    }

    /// Write tag data
    func writeTag(data: NFCTagData, completion: @escaping (Bool) -> Void) {
        guard isCardPresent else {
            statusMessage = "No card present"
            completion(false)
            return
        }

        statusMessage = "Writing tag..."

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else {
                completion(false)
                return
            }

            let bytes = data.toBytes()

            if self.pcsc.writeTagData(bytes) {
                DispatchQueue.main.async {
                    self.statusMessage = "Tag written successfully"
                    completion(true)

                    // Play success sound
                    NSSound.beep()
                }
            } else {
                DispatchQueue.main.async {
                    self.statusMessage = "Failed to write tag"
                    completion(false)
                }
            }
        }
    }

    /// Format tag (write capability container)
    func formatTag(completion: @escaping (Bool) -> Void) {
        guard isCardPresent else {
            statusMessage = "No card present"
            completion(false)
            return
        }

        statusMessage = "Formatting tag..."

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else {
                completion(false)
                return
            }

            if self.pcsc.formatTag() {
                DispatchQueue.main.async {
                    self.statusMessage = "Tag formatted successfully"
                    completion(true)
                }
            } else {
                DispatchQueue.main.async {
                    self.statusMessage = "Failed to format tag"
                    completion(false)
                }
            }
        }
    }

    // MARK: - Cleanup

    deinit {
        stopReader()
    }
}
