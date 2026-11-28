import OSLog
import SwiftUI
import UIKit

private let lifecycleLog = Logger(subsystem: "com.graph.mobile.ios", category: "lifecycle")

/// iOS process lifecycle. Scenes are handled by SwiftUI below; this covers launch.
final class MobileAppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        lifecycleLog.info("application launched")
        return true
    }
}

@main
struct GraphMobileApp: App {
    @UIApplicationDelegateAdaptor(MobileAppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        // One full-screen scene. iOS suspends it in the background, so there is no
        // "quit" and no menu bar: the scene phase is the lifecycle to observe.
        WindowGroup {
            MobileHomeView()
        }
        .onChange(of: scenePhase) { _, phase in
            lifecycleLog.info("scene phase: \(String(describing: phase), privacy: .public)")
        }
    }
}
