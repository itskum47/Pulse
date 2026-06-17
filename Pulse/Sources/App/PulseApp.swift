import SwiftUI

/// Pulse — Intelligent macOS System Monitor
/// Menu bar app with popover dashboard
@main
struct PulseApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // No WindowGroup — this is a menu bar-only app (LSUIElement)
        Settings {
            EmptyView()
        }
    }
}
