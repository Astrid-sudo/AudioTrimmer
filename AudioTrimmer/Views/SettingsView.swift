import SwiftUI

struct SettingsView: View {
    @State private var viewModel = SettingsViewModel()
    @State private var trimmerConfig: AudioTrimmerConfig?

    var body: some View {
        Form {
            Section("Track Length (seconds)") {
                TextField("e.g. 120", text: $viewModel.trackLengthText)
                    .keyboardType(.decimalPad)
            }

            Section("KeyTime Points (% separated by commas)") {
                TextField("e.g. 10, 25, 40, 60, 80", text: $viewModel.keyTimePointsText)
                    .keyboardType(.default)
            }

            Section("Timeline Selection Length (%)") {
                TextField("e.g. 10", text: $viewModel.timelineLengthText)
                    .keyboardType(.decimalPad)
            }

            if let error = viewModel.validationError {
                Section {
                    Text(error)
                        .foregroundStyle(.red)
                }
            }

            Section {
                Button {
                    trimmerConfig = viewModel.buildConfig()
                } label: {
                    Text("Open Trimmer")
                        .frame(maxWidth: .infinity)
                        .fontWeight(.semibold)
                }
            }
        }
        .navigationTitle("Settings")
        .navigationDestination(item: $trimmerConfig) { config in
            Text("Trimmer Placeholder for \(Int(config.trackLength))s track")
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
