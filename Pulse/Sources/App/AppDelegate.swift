import AppKit
import SwiftUI

/// AppDelegate manages the menu bar status item and popover lifecycle.
/// Uses NSStatusItem + NSPopover for maximum control over positioning and behavior.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, @unchecked Sendable {
    private var statusItem: NSStatusItem?
    private var popover: NSPopover?
    private var eventMonitor: Any?

    // MARK: - Lifecycle

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
        setupPopover()
        setupEventMonitor()

        // Hide dock icon (backup — Info.plist LSUIElement should handle this)
        NSApp.setActivationPolicy(.accessory)
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let eventMonitor {
            NSEvent.removeMonitor(eventMonitor)
        }
    }

    // MARK: - Status Item (Menu Bar)

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        guard let button = statusItem?.button else { return }

        // Default: icon only. Phase 2 adds live stats text.
        button.image = NSImage(systemSymbolName: "bolt.fill", accessibilityDescription: "Pulse")
        button.image?.size = NSSize(width: 16, height: 16)
        button.action = #selector(togglePopover)
        button.target = self
    }

    // MARK: - Popover

    private func setupPopover() {
        popover = NSPopover()
        popover?.contentSize = NSSize(width: 380, height: 650) // Compact mode
        popover?.behavior = .transient // Click-outside-to-close
        popover?.animates = true

        let dashboardView = DashboardView()
        popover?.contentViewController = NSHostingController(rootView: dashboardView)
    }

    @objc private func togglePopover() {
        guard let popover, let button = statusItem?.button else { return }

        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)

            // Ensure the popover window becomes key
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    // MARK: - Event Monitor (click-outside-to-close backup)

    private func setupEventMonitor() {
        eventMonitor = NSEvent.addGlobalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown]
        ) { [weak self] _ in
            Task { @MainActor in
                if let popover = self?.popover, popover.isShown {
                    popover.performClose(nil)
                }
            }
        }
    }

    // MARK: - Public API for Status Item Updates

    /// Update the menu bar text with live stats (called by monitoring services in Phase 2)
    func updateMenuBarText(_ text: String?) {
        guard let button = statusItem?.button else { return }
        if let text, !text.isEmpty {
            button.title = " \(text)"
        } else {
            button.title = ""
        }
    }
}
