# Graph for iOS (mobile)

A **mobile** application for iPhone and iPad. It is an Xcode project generated from
`project.yml` with XcodeGen, written with SwiftUI and UIKit. It is not the macOS
desktop app, which lives in [`apps/desktop-macos`](../../desktop-macos/README.md) and
shares no code with it.

```bash
brew install xcodegen
cd apps/mobile/ios
xcodegen generate     # creates GraphMobileIOS.xcodeproj (generated; not committed)
open GraphMobileIOS.xcodeproj
# or: xcodebuild -project GraphMobileIOS.xcodeproj -scheme GraphMobileIOS \
#       -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

| File | Role |
| --- | --- |
| `project.yml` | XcodeGen spec: iOS 17 or later, bundle `com.graph.mobile.ios`, display name, orientations |
| `Sources/GraphMobileIOS/GraphMobileApp.swift` | `@main` app, `UIApplicationDelegateAdaptor`, scene-phase logging |
| `Sources/GraphMobileIOS/MobileHomeView.swift` | The one starter screen, in a `NavigationStack` |

It builds only on macOS with Xcode. Nothing here has been built or run on the Linux
development machine; the sources were only syntax-checked. Running on a device needs a
signing team, which is deliberately not configured.
