import SwiftUI

struct ContentView: View {
    @State private var trimmerConfig: AudioTrimmerConfig?

    var body: some View {
        NavigationStack {
            SettingsView(onOpenTrimmer: { trimmerConfig = $0 })
                .navigationDestination(item: $trimmerConfig) { config in
                    AudioTrimmerView(config: config)
                }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
