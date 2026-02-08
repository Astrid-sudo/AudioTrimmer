import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            SettingsView()
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
