import SwiftUI

struct ContentView: View {
    @State private var trimmerConfig: AudioTrimmerConfig?
    @State private var engine = MockPlaybackEngine()

    var body: some View {
        NavigationStack {
            SettingsView(onOpenTrimmer: { trimmerConfig = $0 })
                .navigationDestination(item: $trimmerConfig) { config in
                    AudioTrimmerView(config: config, engine: engine)
                }
        }
    }
}

#Preview {
    ContentView()
}
