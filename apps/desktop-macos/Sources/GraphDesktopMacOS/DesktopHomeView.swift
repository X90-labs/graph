import SwiftUI

struct DesktopHomeView: View {
    var body: some View {
        VStack(spacing: 8) {
            Text("Graph Research Labs")
                .font(.largeTitle.weight(.semibold))
            Text("macOS desktop application")
                .foregroundStyle(.secondary)
            Text("Starter environment ready.")
                .font(.footnote)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
