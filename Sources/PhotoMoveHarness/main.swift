import Foundation
import PhotoMoveCore

let arguments = CommandLine.arguments
let port = arguments.count > 1 ? UInt16(arguments[1]) ?? 8787 : 8787
let token = arguments.count > 2 ? arguments[2] : "smoke-token"
let destination = FileManager.default.temporaryDirectory
    .appendingPathComponent("PhotoMoveSmoke", isDirectory: true)

try? FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true)

let server = PhotoMoveServer(destinationURL: destination, token: token, preferredPort: port)
server.onReady = { actualPort in
    print("READY http://127.0.0.1:\(actualPort)/?t=\(token)")
    fflush(stdout)
}
server.onUpload = { upload in
    print("UPLOAD \(upload.fileName) \(upload.byteCount) duplicate=\(upload.duplicate)")
    fflush(stdout)
}
server.onError = { message in
    fputs("ERROR \(message)\n", stderr)
    fflush(stderr)
}

server.start()
while true {
    RunLoop.main.run(until: Date().addingTimeInterval(1))
}
