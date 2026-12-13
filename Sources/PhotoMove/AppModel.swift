import AppKit
import Combine
import CoreImage.CIFilterBuiltins
import Foundation
import PhotoMoveCore
import Security
import SwiftUI

struct UploadRecord: Identifiable {
    let id = UUID()
    let fileName: String
    let byteCount: Int64
    let uploadedAt: Date
    let duplicate: Bool
    let fileURL: URL
}

@MainActor
final class AppModel: ObservableObject {
    enum ServerState {
        case starting
        case running
        case failed

        var label: String {
            switch self {
            case .starting: return "Menyiapkan"
            case .running: return "Siap menerima"
            case .failed: return "Ada masalah"
            }
        }
    }

    @Published private(set) var serverState: ServerState = .starting
    @Published private(set) var port: UInt16?
    @Published private(set) var lanAddress: String?
    @Published private(set) var connectionURL: String?
    @Published private(set) var qrImage: NSImage?
    @Published private(set) var uploads: [UploadRecord] = []
    @Published private(set) var destinationURL: URL
    @Published private(set) var errorMessage: String?

    let token: String

    private var server: PhotoMoveServer?
    private var hasStarted = false
    private var refreshTimer: Timer?
    private var lastAttentionRequest: Date?

    var receivedCount: Int {
        uploads.filter { !$0.duplicate }.count
    }

    var duplicateCount: Int {
        uploads.filter(\.duplicate).count
    }

    var receivedBytes: Int64 {
        uploads.filter { !$0.duplicate }.reduce(0) { $0 + $1.byteCount }
    }

    var hasConnection: Bool { connectionURL != nil }

    init() {
        token = Self.makeToken()
        destinationURL = Self.initialDestination()

        do {
            try FileManager.default.createDirectory(at: destinationURL, withIntermediateDirectories: true)
        } catch {
            let fallback = FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent("Downloads/PhotoMove", isDirectory: true)
            try? FileManager.default.createDirectory(at: fallback, withIntermediateDirectories: true)
            destinationURL = fallback
        }
    }

    func startIfNeeded() {
        guard !hasStarted else { return }
        hasStarted = true
        serverState = .starting
        errorMessage = nil

        let server = PhotoMoveServer(destinationURL: destinationURL, token: token)
        server.onReady = { [weak self] port in
            DispatchQueue.main.async {
                self?.handleServerReady(port: port)
            }
        }
        server.onUpload = { [weak self] upload in
            DispatchQueue.main.async {
                self?.handleUpload(upload)
            }
        }
        server.onError = { [weak self] message in
            DispatchQueue.main.async {
                self?.serverState = .failed
                self?.errorMessage = message
            }
        }
        self.server = server
        server.start()

        refreshTimer?.invalidate()
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 4, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.refreshConnectionInfo()
            }
        }
    }

    func chooseDestination() {
        NSApp.activate(ignoringOtherApps: true)

        let panel = NSOpenPanel()
        panel.title = "Pilih folder foto di Mac"
        panel.message = "Semua foto dan video dari HP akan disimpan ke folder ini."
        panel.prompt = "Pilih Folder"
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true
        panel.directoryURL = destinationURL

        guard panel.runModal() == .OK, let selectedURL = panel.url else { return }
        setDestination(selectedURL)
    }

    func setDestination(_ url: URL) {
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory), isDirectory.boolValue else {
            return
        }

        do {
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        } catch {
            errorMessage = "Folder tersebut tidak bisa ditulis."
            return
        }

        destinationURL = url
        server?.destinationURL = url
        UserDefaults.standard.set(url.path, forKey: "destinationPath")
        errorMessage = nil
    }

    func openDestination() {
        try? FileManager.default.createDirectory(at: destinationURL, withIntermediateDirectories: true)
        NSWorkspace.shared.open(destinationURL)
    }

    func copyConnectionLink() {
        guard let connectionURL else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(connectionURL, forType: .string)
    }

    func clearHistory() {
        uploads.removeAll()
    }

    func retryServer() {
        server?.stop()
        server = nil
        hasStarted = false
        startIfNeeded()
    }

    private func handleServerReady(port: UInt16) {
        self.port = port
        serverState = .running
        errorMessage = nil
        refreshConnectionInfo()
    }

    private func refreshConnectionInfo() {
        guard let port else { return }
        let newAddress = DeviceNetwork.localIPv4Address()
        lanAddress = newAddress

        guard let newAddress else {
            connectionURL = nil
            qrImage = nil
            return
        }

        let newURL = "http://\(newAddress):\(port)/?t=\(token)"
        guard newURL != connectionURL else { return }
        connectionURL = newURL
        qrImage = Self.makeQRCode(from: newURL)
    }

    private func handleUpload(_ upload: ReceivedUpload) {
        uploads.insert(
            UploadRecord(
                fileName: upload.fileName,
                byteCount: upload.byteCount,
                uploadedAt: upload.uploadedAt,
                duplicate: upload.duplicate,
                fileURL: upload.fileURL
            ),
            at: 0
        )
        if uploads.count > 200 {
            uploads.removeLast(uploads.count - 200)
        }

        if !upload.duplicate {
            let now = Date()
            if lastAttentionRequest == nil || now.timeIntervalSince(lastAttentionRequest!) > 3 {
                NSApp.requestUserAttention(.informationalRequest)
                lastAttentionRequest = now
            }
        }
    }

    private static func initialDestination() -> URL {
        if let savedPath = UserDefaults.standard.string(forKey: "destinationPath") {
            let savedURL = URL(fileURLWithPath: savedPath, isDirectory: true)
            var isDirectory: ObjCBool = false
            if FileManager.default.fileExists(atPath: savedURL.path, isDirectory: &isDirectory),
               isDirectory.boolValue {
                return savedURL
            }
        }

        let pictures = FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask).first
            ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Pictures", isDirectory: true)
        return pictures.appendingPathComponent("PhotoMove", isDirectory: true)
    }

    private static func makeToken() -> String {
        var bytes = [UInt8](repeating: 0, count: 24)
        if SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes) == errSecSuccess {
            return bytes.map { String(format: "%02x", $0) }.joined()
        }
        return UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()
    }

    private static func makeQRCode(from value: String) -> NSImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(value.utf8)
        filter.correctionLevel = "M"

        guard let output = filter.outputImage else { return nil }
        let scaled = output.transformed(by: CGAffineTransform(scaleX: 12, y: 12))
        let representation = NSCIImageRep(ciImage: scaled)
        let image = NSImage(size: representation.size)
        image.addRepresentation(representation)
        return image
    }
}
