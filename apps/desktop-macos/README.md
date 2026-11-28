# Graph for macOS (desktop)

A **desktop** application: a resizable window with a menu bar and a Dock icon. It is
a Swift Package (`GraphDesktopMacOS`) written with SwiftUI and AppKit. It is not the
iOS app, which lives in [`apps/mobile/ios`](../mobile/ios/README.md) and shares no code
with it.

```bash
swift build      # compile
swift run        # open the window (macOS 14 or later)
```

| File | Role |
| --- | --- |
| `Package.swift` | SwiftPM manifest, macOS 14 or later |
| `Sources/GraphDesktopMacOS/GraphDesktopApp.swift` | `@main` app, `NSApplicationDelegateAdaptor`, window scene |
| `Sources/GraphDesktopMacOS/DesktopHomeView.swift` | The one starter screen |

It builds only on macOS. Nothing here has been built or run on the Linux development
machine; the sources were only syntax-checked.
