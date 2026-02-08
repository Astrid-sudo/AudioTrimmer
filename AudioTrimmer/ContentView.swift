import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            Text("Settings Placeholder")
                .navigationDestination(for: AudioTrimmerConfig.self) { config in
                    Text("Trimmer Placeholder")
                }
        }
    }
}

#Preview {
    ContentView()
}
