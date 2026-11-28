import SwiftUI

struct MobileHomeView: View {
    var body: some View {
        // Navigation title and safe areas are how an iPhone or iPad shows the title.
        NavigationStack {
            VStack(spacing: 8) {
                Text("iOS mobile application")
                    .foregroundStyle(.secondary)
                Text("Starter environment ready.")
                    .font(.footnote)
                    .foregroundStyle(.tertiary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle("Graph Research Labs")
        }
    }
}
