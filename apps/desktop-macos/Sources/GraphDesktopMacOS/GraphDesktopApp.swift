import AppKit
import SwiftUI

/// macOS lifecycle. A SwiftPM executable is not an app bundle, so it must claim a
/// regular activation policy to get a Dock icon, a menu bar, and keyboard focus.
final class DesktopAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate()
    }

    /// Desktop convention here: closing the last window quits the app.
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

@main
struct GraphDesktopApp: App {
    @NSApplicationDelegateAdaptor(DesktopAppDelegate.self) private var appDelegate

    var body: some Scene {
        // A resizable window with a menu bar, not a full-screen scene.
        WindowGroup("Graph Research Labs") {
            DesktopHomeView()
                .frame(minWidth: 480, minHeight: 320)
        }
        .defaultSize(width: 960, height: 640)
    }
}
