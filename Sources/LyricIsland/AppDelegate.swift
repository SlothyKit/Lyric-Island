import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var window: NSPanel!
    private let store = LyricsStore()
    private var statusItem: NSStatusItem!

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setupStatusItem()
        setupWindow()
        store.start()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "music.note", accessibilityDescription: "LyricIsland")
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Quit LyricIsland", action: #selector(quit), keyEquivalent: "q"))
        menu.items.forEach { $0.target = self }
        statusItem.menu = menu
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }

    private func setupWindow() {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 300, height: 70),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .floating
        panel.ignoresMouseEvents = true
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false

        let hosting = NSHostingView(rootView: IslandPillView(store: store))
        panel.contentView = hosting

        window = panel
        positionWindow()
        window.orderFrontRegardless()

        NotificationCenter.default.addObserver(
            self, selector: #selector(positionWindow),
            name: NSApplication.didChangeScreenParametersNotification, object: nil
        )
    }

    @objc private func positionWindow() {
        guard let screen = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? NSScreen.main else { return }
        let notchHeight = screen.safeAreaInsets.top > 0 ? screen.safeAreaInsets.top : 32
        let pillWidth: CGFloat = 300
        let pillHeight: CGFloat = 70
        let gap: CGFloat = 6

        let x = screen.frame.midX - pillWidth / 2
        let y = screen.frame.maxY - notchHeight - gap - pillHeight

        window.setFrame(NSRect(x: x, y: y, width: pillWidth, height: pillHeight), display: true)
    }
}
