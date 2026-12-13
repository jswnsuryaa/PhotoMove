import CryptoKit
import Foundation
import Network

public struct ReceivedUpload: Sendable {
    public let fileName: String
    public let byteCount: Int64
    public let duplicate: Bool
    public let fileURL: URL
    public let uploadedAt: Date

    public init(fileName: String, byteCount: Int64, duplicate: Bool, fileURL: URL, uploadedAt: Date = Date()) {
        self.fileName = fileName
        self.byteCount = byteCount
        self.duplicate = duplicate
        self.fileURL = fileURL
        self.uploadedAt = uploadedAt
    }
}

public final class PhotoMoveServer: @unchecked Sendable {
    public var onReady: ((UInt16) -> Void)?
    public var onUpload: ((ReceivedUpload) -> Void)?
    public var onError: ((String) -> Void)?
    public var onStop: (() -> Void)?

    fileprivate let accessToken: String
    fileprivate let queue = DispatchQueue(
        label: "com.photomove.server",
        qos: .userInitiated,
        attributes: .concurrent
    )

    private let preferredPort: UInt16
    private let stateLock = NSLock()
    private var storedDestinationURL: URL
    private var listener: NWListener?

    public var destinationURL: URL {
        get {
            stateLock.lock()
            defer { stateLock.unlock() }
            return storedDestinationURL
        }
        set {
            stateLock.lock()
            storedDestinationURL = newValue
            stateLock.unlock()
            try? FileManager.default.createDirectory(at: newValue, withIntermediateDirectories: true)
        }
    }

    public init(destinationURL: URL, token: String, preferredPort: UInt16 = 8787) {
        self.storedDestinationURL = destinationURL
        self.accessToken = token
        self.preferredPort = preferredPort
        try? FileManager.default.createDirectory(at: destinationURL, withIntermediateDirectories: true)
    }

    public func start() {
        guard listener == nil else { return }
        startListener(on: preferredPort, allowFallback: true)
    }

    public func stop() {
        listener?.cancel()
        listener = nil
        onStop?()
    }

    private func startListener(on port: UInt16, allowFallback: Bool) {
        do {
            let parameters = NWParameters.tcp
            parameters.allowLocalEndpointReuse = true
            let endpointPort = NWEndpoint.Port(rawValue: port) ?? .any
            let listener = try NWListener(using: parameters, on: endpointPort)
            self.listener = listener

            listener.stateUpdateHandler = { [weak self, weak listener] state in
                guard let self, let listener else { return }

                switch state {
                case .ready:
                    let actualPort = listener.port?.rawValue ?? port
                    self.onReady?(actualPort)
                case .failed(let error):
                    listener.cancel()
                    if self.listener === listener {
                        self.listener = nil
                    }
                    if allowFallback && port != 0 {
                        self.startListener(on: 0, allowFallback: false)
                    } else {
                        self.onError?("Server tidak bisa dimulai: \(error.localizedDescription)")
                    }
                case .cancelled:
                    if self.listener === listener {
                        self.listener = nil
                    }
                default:
                    break
                }
            }

            listener.newConnectionHandler = { [weak self] connection in
                guard let self else {
                    connection.cancel()
                    return
                }
                HTTPSession(server: self, connection: connection).start()
            }

            listener.start(queue: queue)
        } catch {
            if allowFallback && port != 0 {
                startListener(on: 0, allowFallback: false)
            } else {
                onError?("Server tidak bisa dimulai: \(error.localizedDescription)")
            }
        }
    }
}

private final class HTTPSession: @unchecked Sendable {
    private let server: PhotoMoveServer
    private let connection: NWConnection
    private let maximumUploadSize: Int64 = 16 * 1024 * 1024 * 1024

    private var headerBuffer = Data()
    private var headersParsed = false
    private var method = ""
    private var target = ""
    private var query: [String: String] = [:]
    private var headers: [String: String] = [:]

    private var bodyRemaining: Int64 = 0
    private var uploadDestination: URL?
    private var uploadName = ""
    private var temporaryURL: URL?
    private var fileHandle: FileHandle?
    private var hasher = SHA256()
    private var bytesWritten: Int64 = 0
    private var responseSent = false

    init(server: PhotoMoveServer, connection: NWConnection) {
        self.server = server
        self.connection = connection
    }

    func start() {
        connection.stateUpdateHandler = { [weak self] state in
            switch state {
            case .failed, .cancelled:
                self?.discardPartialUpload()
            default:
                break
            }
        }
        connection.start(queue: server.queue)
        receiveNextChunk()
    }

    private func receiveNextChunk() {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 128 * 1024) {
            data, _, isComplete, error in
            guard !self.responseSent else { return }

            if let data, !data.isEmpty {
                self.consume(data)
            }

            guard !self.responseSent else { return }

            if error != nil {
                self.discardPartialUpload()
                self.connection.cancel()
                return
            }

            if isComplete {
                self.discardPartialUpload()
                self.connection.cancel()
                return
            }

            self.receiveNextChunk()
        }
    }

    private func consume(_ data: Data) {
        if headersParsed {
            consumeBody(data)
            return
        }

        headerBuffer.append(data)
        let separator = Data("\r\n\r\n".utf8)
        guard let separatorRange = headerBuffer.range(of: separator) else {
            if headerBuffer.count > 256 * 1024 {
                respond(status: 431, contentType: "text/plain; charset=utf-8", body: Data("Header terlalu besar.".utf8))
            }
            return
        }

        let head = Data(headerBuffer[..<separatorRange.lowerBound])
        let extra = Data(headerBuffer[separatorRange.upperBound...])
        headersParsed = true

        guard parseHeaders(head) else {
            respond(status: 400, contentType: "text/plain; charset=utf-8", body: Data("Permintaan tidak valid.".utf8))
            return
        }

        if method == "POST" {
            guard let contentLengthText = headers["content-length"],
                  let contentLength = Int64(contentLengthText),
                  contentLength > 0 else {
                respond(status: 411, contentType: "text/plain; charset=utf-8", body: Data("Ukuran file tidak diketahui.".utf8))
                return
            }

            guard contentLength <= maximumUploadSize else {
                respond(status: 413, contentType: "text/plain; charset=utf-8", body: Data("File terlalu besar.".utf8))
                return
            }

            bodyRemaining = contentLength
            guard prepareUpload() else { return }
            if !extra.isEmpty {
                consumeBody(extra)
            }
        } else {
            handleReadRequest()
        }
    }

    private func parseHeaders(_ data: Data) -> Bool {
        guard let text = String(data: data, encoding: .utf8) else { return false }
        let lines = text.components(separatedBy: "\r\n")
        guard let requestLine = lines.first else { return false }
        let parts = requestLine.split(separator: " ", maxSplits: 2, omittingEmptySubsequences: true)
        guard parts.count >= 2 else { return false }

        method = String(parts[0]).uppercased()
        target = String(parts[1])

        for line in lines.dropFirst() {
            guard let colon = line.firstIndex(of: ":") else { continue }
            let key = String(line[..<colon]).trimmingCharacters(in: .whitespaces).lowercased()
            let value = String(line[line.index(after: colon)...]).trimmingCharacters(in: .whitespaces)
            headers[key] = value
        }

        guard let components = URLComponents(string: "http://localhost\(target)") else {
            return false
        }
        query = Dictionary(
            uniqueKeysWithValues: (components.queryItems ?? []).map { ($0.name, $0.value ?? "") }
        )
        return true
    }

    private func prepareUpload() -> Bool {
        guard query["t"] == server.accessToken else {
            respondJSON(status: 403, object: ["ok": false, "error": "Link sudah tidak valid. Scan ulang QR dari Mac."])
            return false
        }

        let rawName = query["name"] ?? "Foto"
        uploadName = Self.sanitizedFileName(rawName)
        let destination = server.destinationURL

        do {
            try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true)
        } catch {
            respondJSON(status: 500, object: ["ok": false, "error": "Folder tujuan tidak bisa diakses."])
            return false
        }

        let temporary = destination.appendingPathComponent(".PhotoMove-\(UUID().uuidString).part")
        guard FileManager.default.createFile(atPath: temporary.path, contents: nil) else {
            respondJSON(status: 500, object: ["ok": false, "error": "Tidak bisa membuat file di folder tujuan."])
            return false
        }

        do {
            fileHandle = try FileHandle(forWritingTo: temporary)
        } catch {
            try? FileManager.default.removeItem(at: temporary)
            respondJSON(status: 500, object: ["ok": false, "error": "Tidak bisa menulis ke folder tujuan."])
            return false
        }

        uploadDestination = destination
        temporaryURL = temporary
        hasher = SHA256()
        bytesWritten = 0
        return true
    }

    private func consumeBody(_ data: Data) {
        guard let fileHandle, bodyRemaining > 0 else { return }
        let count = Int(min(Int64(data.count), bodyRemaining))
        guard count > 0 else { return }

        let chunk = Data(data.prefix(count))
        do {
            try fileHandle.write(contentsOf: chunk)
        } catch {
            discardPartialUpload()
            respondJSON(status: 507, object: ["ok": false, "error": "Penyimpanan Mac penuh atau folder tidak bisa ditulis."])
            return
        }

        hasher.update(data: chunk)
        bytesWritten += Int64(count)
        bodyRemaining -= Int64(count)

        if bodyRemaining == 0 {
            finishUpload()
        }
    }

    private func finishUpload() {
        guard !responseSent else { return }
        guard let temporaryURL, let destination = uploadDestination else {
            respondJSON(status: 500, object: ["ok": false, "error": "Upload tidak lengkap."])
            return
        }

        try? fileHandle?.close()
        fileHandle = nil

        let digest = hasher.finalize().map { String(format: "%02x", $0) }.joined()
        let existingURL = destination.appendingPathComponent(uploadName)
        var finalURL = existingURL
        var duplicate = false

        if FileManager.default.fileExists(atPath: existingURL.path) {
            if fileSize(at: existingURL) == bytesWritten,
               sha256(at: existingURL) == digest {
                duplicate = true
            } else {
                finalURL = uniqueURL(for: uploadName, in: destination)
            }
        }

        do {
            if duplicate {
                try? FileManager.default.removeItem(at: temporaryURL)
            } else {
                try FileManager.default.moveItem(at: temporaryURL, to: finalURL)
            }
        } catch {
            try? FileManager.default.removeItem(at: temporaryURL)
            respondJSON(status: 500, object: ["ok": false, "error": "File gagal dipindahkan ke folder tujuan."])
            return
        }

        self.temporaryURL = nil
        let resolvedName = finalURL.lastPathComponent
        let record = ReceivedUpload(
            fileName: resolvedName,
            byteCount: bytesWritten,
            duplicate: duplicate,
            fileURL: finalURL
        )
        server.onUpload?(record)

        respondJSON(
            status: 200,
            object: [
                "ok": true,
                "name": resolvedName,
                "bytes": bytesWritten,
                "duplicate": duplicate,
            ]
        )
    }

    private func handleReadRequest() {
        guard let components = URLComponents(string: "http://localhost\(target)") else {
            respond(status: 400, contentType: "text/plain; charset=utf-8", body: Data("Bad request.".utf8))
            return
        }

        let path = components.path

        if path == "/favicon.ico" {
            respond(status: 204, contentType: "image/x-icon", body: Data())
            return
        }

        let tokenIsValid = query["t"] == server.accessToken
        if path == "/api/ping" {
            if tokenIsValid {
                respondJSON(status: 200, object: ["ok": true, "app": "PhotoMove"])
            } else {
                respondJSON(status: 403, object: ["ok": false, "error": "Invalid token"])
            }
            return
        }

        guard path == "/" || path == "/index.html" else {
            respond(status: 404, contentType: "text/plain; charset=utf-8", body: Data("Halaman tidak ditemukan.".utf8))
            return
        }

        if tokenIsValid {
            respond(
                status: 200,
                contentType: "text/html; charset=utf-8",
                body: Data(MobilePage.html.utf8)
            )
        } else {
            respond(
                status: 403,
                contentType: "text/html; charset=utf-8",
                body: Data(Self.invalidLinkPage.utf8)
            )
        }
    }

    private func respondJSON(status: Int, object: [String: Any]) {
        let body = (try? JSONSerialization.data(withJSONObject: object, options: [])) ?? Data("{}".utf8)
        respond(status: status, contentType: "application/json; charset=utf-8", body: body)
    }

    private func respond(status: Int, contentType: String, body: Data) {
        guard !responseSent else { return }
        responseSent = true

        var head = "HTTP/1.1 \(status) \(Self.reason(for: status))\r\n"
        head += "Content-Type: \(contentType)\r\n"
        head += "Content-Length: \(body.count)\r\n"
        head += "Cache-Control: no-store, max-age=0\r\n"
        head += "Connection: close\r\n"
        head += "Referrer-Policy: no-referrer\r\n"
        head += "X-Content-Type-Options: nosniff\r\n"
        head += "Content-Security-Policy: default-src 'self'; img-src 'self' blob: data:; media-src 'self' blob:; style-src 'unsafe-inline'; script-src 'unsafe-inline'; connect-src 'self'\r\n"
        head += "\r\n"

        var response = Data(head.utf8)
        response.append(body)
        connection.send(content: response, completion: .contentProcessed { [weak self] _ in
            self?.connection.cancel()
        })
    }

    private func discardPartialUpload() {
        try? fileHandle?.close()
        fileHandle = nil
        if let temporaryURL {
            try? FileManager.default.removeItem(at: temporaryURL)
        }
        temporaryURL = nil
    }

    private func uniqueURL(for fileName: String, in directory: URL) -> URL {
        let nsName = fileName as NSString
        let fileExtension = nsName.pathExtension
        let base = nsName.deletingPathExtension
        let suffix = fileExtension.isEmpty ? "" : ".\(fileExtension)"

        for index in 2...9999 {
            let candidate = directory.appendingPathComponent("\(base) (\(index))\(suffix)")
            if !FileManager.default.fileExists(atPath: candidate.path) {
                return candidate
            }
        }
        return directory.appendingPathComponent("\(base)-\(UUID().uuidString.prefix(8))\(suffix)")
    }

    private func fileSize(at url: URL) -> Int64? {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: url.path),
              let number = attributes[.size] as? NSNumber else {
            return nil
        }
        return number.int64Value
    }

    private func sha256(at url: URL) -> String? {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { try? handle.close() }

        var hasher = SHA256()
        while true {
            guard let data = try? handle.read(upToCount: 1024 * 1024), !data.isEmpty else {
                break
            }
            hasher.update(data: data)
        }
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }

    private static func sanitizedFileName(_ raw: String) -> String {
        let slashNormalized = raw.replacingOccurrences(of: "\\", with: "/")
        var name = slashNormalized.split(separator: "/", omittingEmptySubsequences: true).last.map(String.init) ?? ""
        name = name.components(separatedBy: CharacterSet.controlCharacters).joined()
        name = name.replacingOccurrences(of: ":", with: "-")
        name = name.trimmingCharacters(in: .whitespacesAndNewlines)

        if name.isEmpty || name == "." || name == ".." {
            name = "Foto"
        }
        if name.hasPrefix(".") {
            name = "Foto\(name)"
        }

        return String(name.prefix(180))
    }

    private static func reason(for status: Int) -> String {
        switch status {
        case 200: return "OK"
        case 204: return "No Content"
        case 400: return "Bad Request"
        case 403: return "Forbidden"
        case 404: return "Not Found"
        case 411: return "Length Required"
        case 413: return "Payload Too Large"
        case 431: return "Request Header Fields Too Large"
        case 500: return "Internal Server Error"
        case 507: return "Insufficient Storage"
        default: return "Error"
        }
    }

    private static let invalidLinkPage = """
    <!doctype html>
    <html lang="id">
    <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>PhotoMove</title>
      <style>
        body { margin: 0; min-height: 100vh; display: grid; place-items: center; padding: 24px; box-sizing: border-box; background: #f4f7fc; color: #0b1526; font-family: -apple-system, BlinkMacSystemFont, sans-serif; text-align: center; }
        .box { max-width: 390px; padding: 30px 24px; border: 1px solid #e4ebf5; border-radius: 24px; background: white; box-shadow: 0 18px 50px rgba(26, 56, 102, 0.08); }
        .icon { width: 58px; height: 58px; margin: 0 auto 16px; display: grid; place-items: center; border-radius: 18px; background: #eef4ff; font-size: 28px; }
        h1 { margin: 0 0 8px; font-size: 22px; letter-spacing: -0.03em; }
        p { margin: 0; color: #6b778c; font-size: 14px; line-height: 1.55; }
      </style>
    </head>
    <body>
      <div class="box">
        <div class="icon">🔒</div>
        <h1>Link sudah tidak berlaku</h1>
        <p>Buka aplikasi PhotoMove di Mac, lalu scan QR terbaru untuk mulai mengirim foto.</p>
      </div>
    </body>
    </html>
    """
}
