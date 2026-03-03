import SwiftUI

struct SettingsView: View {
    let onOpenTrimmer: (AudioTrimmerConfig) -> Void

    @State private var store: Store<SettingsFeature.State, SettingsFeature.Action>
    @FocusState private var trackLengthFocused: Bool

    init(onOpenTrimmer: @escaping (AudioTrimmerConfig) -> Void) {
        self.onOpenTrimmer = onOpenTrimmer
        _store = State(initialValue: Store(
            initialState: SettingsFeature.State(),
            reducer: SettingsFeature.reducer(onSuccess: onOpenTrimmer)
        ))
    }

    var body: some View {
        Form {
            Section("Track Length (seconds)") {
                TextField(
                    "e.g. 120",
                    text: Binding(
                        get: { store.state.trackLengthText },
                        set: { store.send(.setTrackLengthText($0)) }
                    )
                )
                .keyboardType(.decimalPad)
                .focused($trackLengthFocused)
                .onChange(of: trackLengthFocused) { _, focused in
                    if !focused { store.send(.validateTrackLength) }
                }
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button("Done") {
                            trackLengthFocused = false
                        }
                    }
                }
                if let warning = store.state.trackLengthWarning {
                    Text(warning)
                        .font(.caption)
                        .foregroundStyle(.yellow)
                }
            }

            Section("KeyTime Points (%)") {
                ForEach(store.state.keyTimePoints) { point in
                    HStack {
                        Picker("KeyTime", selection: Binding(
                            get: {
                                store.state.keyTimePoints.first(where: { $0.id == point.id })?.percentage ?? point.percentage
                            },
                            set: { store.send(.setKeyTimePercentage(id: point.id, percentage: $0)) }
                        )) {
                            ForEach(1...100, id: \.self) { value in
                                Text("\(value)%").tag(value)
                            }
                        }

                        if store.state.canRemoveKeyTime {
                            Button(role: .destructive) {
                                store.send(.removeKeyTime(id: point.id))
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundStyle(.red)
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                }

                if store.state.canAddKeyTime {
                    Button {
                        store.send(.addKeyTime)
                    } label: {
                        Label("Add KeyTime", systemImage: "plus.circle.fill")
                    }
                }
            }

            Section("Timeline Selection Length (%)") {
                Picker("Length", selection: Binding(
                    get: { store.state.timelineLengthPercent },
                    set: { store.send(.setTimelineLengthPercent($0)) }
                )) {
                    ForEach(1...100, id: \.self) { value in
                        Text("\(value)%").tag(value)
                    }
                }
                .pickerStyle(.wheel)
                .frame(height: Sizing.pickerHeight)
            }

            if let error = store.state.validationError {
                Section {
                    Text(error)
                        .foregroundStyle(.red)
                }
            }

            Section {
                Button {
                    store.send(.buildConfigTapped)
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
