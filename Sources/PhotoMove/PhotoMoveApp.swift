import SwiftUI
import AppKit

@main
struct PhotoMoveApp: App {
    @StateObject private var model = AppModel()

    init() {
        // Tampilan PhotoMove selalu terang, apa pun mode tampilan Mac.
        NSApplication.shared.appearance = NSAppearance(named: .aqua)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(model)
                .preferredColorScheme(.light)
                .background(AppTheme.canvas)
        }
        .defaultSize(width: 940, height: 730)
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Pilih Folder Tujuan…") {
                    model.chooseDestination()
                }
                .keyboardShortcut("o", modifiers: .command)

                Button("Buka Folder Tujuan") {
                    model.openDestination()
                }
                .keyboardShortcut("o", modifiers: [.command, .shift])
            }
        }
    }
}
