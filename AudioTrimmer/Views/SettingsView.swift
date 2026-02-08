import SwiftUI

struct SettingsView: View {
    let onOpenTrimmer: (AudioTrimmerConfig) -> Void

    @State private var viewModel = SettingsViewModel()
    @FocusState private var trackLengthFocused: Bool

    var body: some View {
        Form {
            Section("Track Length (seconds)") {
                TextField("e.g. 120", text: $viewModel.trackLengthText)
                    .keyboardType(.decimalPad)
                    .focused($trackLengthFocused)
                    .onChange(of: trackLengthFocused) { _, focused in
                        if !focused { viewModel.validateTrackLength() }
                    }
                    .toolbar {
                        ToolbarItemGroup(placement: .keyboard) {
                            Spacer()
                            Button("Done") {
                                trackLengthFocused = false
                            }
                        }
                    }
                if let warning = viewModel.trackLengthWarning {
                    Text(warning)
                        .font(.caption)
                        .foregroundStyle(.yellow)
                }
            }

            Section("KeyTime Points (%)") {
                ForEach($viewModel.keyTimePoints) { $point in
                    HStack {
                        Picker("KeyTime", selection: $point.percentage) {
                            ForEach(1...100, id: \.self) { value in
                                Text("\(value)%").tag(value)
                            }
                        }

                        if viewModel.canRemoveKeyTime {
                            Button(role: .destructive) {
                                viewModel.removeKeyTime(id: point.id)
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundStyle(.red)
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                }

                if viewModel.canAddKeyTime {
                    Button {
                        viewModel.addKeyTime()
                    } label: {
                        Label("Add KeyTime", systemImage: "plus.circle.fill")
                    }
                }
            }

            Section("Timeline Selection Length (%)") {
                Picker("Length", selection: $viewModel.timelineLengthPercent) {
                    ForEach(1...100, id: \.self) { value in
                        Text("\(value)%").tag(value)
                    }
                }
                .pickerStyle(.wheel)
                .frame(height: Sizing.pickerHeight)
            }

            if let error = viewModel.validationError {
                Section {
                    Text(error)
                        .foregroundStyle(.red)
                }
            }

            Section {
                Button {
                    if let config = viewModel.buildConfig() {
                        onOpenTrimmer(config)
                    }
                } label: {
                    Text("Open Trimmer")
                        .frame(maxWidth: .infinity)
                        .fontWeight(.semibold)
                }
            }
        }
        .navigationTitle("Settings")
    }
}

#Preview {
    NavigationStack {
        SettingsView(onOpenTrimmer: { _ in })
    }
}
