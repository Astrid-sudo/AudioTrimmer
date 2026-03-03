import Foundation

// MARK: - SettingsFeature
//
// A TCA "Feature" is a namespace enum that groups three things together:
//   State   — all data this screen needs
//   Action  — every event that can happen on this screen
//   reducer — the rules for how State changes in response to each Action
//
// Why a namespace enum? It cannot be instantiated; it's purely organisational.
//
// Suggested reading order:
//   1. State  — understand what data the screen holds
//   2. Action — understand what the user can do
//   3. reducer — understand how each action changes the data

enum SettingsFeature {

    // MARK: - State
    //
    // A snapshot of everything this screen needs to display at a given moment.
    // Plain struct — data only, no behaviour.
    // The UI reads exclusively from here.
    struct State {
        var trackLengthText: String = "120"
        var keyTimePoints: [KeyTimePoint] = [10, 25, 40, 60].map { KeyTimePoint(percentage: $0) }
        var timelineLengthPercent: Int = 10
        var validationError: String?
        var trackLengthWarning: String?

        // Computed properties are fine in State — the View reads them like any other field.
        var canAddKeyTime: Bool { keyTimePoints.count < 5 }
        var canRemoveKeyTime: Bool { keyTimePoints.count > 1 }
    }

    // MARK: - Action
    //
    // The complete inventory of events that can occur on this screen.
    // An Action only *describes* what happened — it does not execute any logic.
    //
    // Reading this enum gives you an instant overview of all possible interactions:
    //   - typing in the TextField
    //   - losing focus on the TextField (triggers validation)
    //   - adding / removing / changing a KeyTime
    //   - changing the timeline length
    //   - tapping the Open Trimmer button
    enum Action {
        case setTrackLengthText(String)
        case validateTrackLength
        case addKeyTime
        case removeKeyTime(id: UUID)
        case setKeyTimePercentage(id: UUID, percentage: Int)
        case setTimelineLengthPercent(Int)
        case buildConfigTapped
    }

    // MARK: - Reducer
    //
    // A factory function that returns the actual reducer closure.
    //
    // Why a factory? The reducer needs `onSuccess` (an externally injected navigation
    // callback), so the factory lets the closure capture it.
    //
    // onSuccess: called when validation passes and a valid Config is built.
    //   In practice this triggers navigation in ContentView.
    //   Note: navigation state is NOT stored inside SettingsFeature.State.
    //   The feature stays unaware of navigation by delegating it via callback.
    static func reducer(
        onSuccess: @escaping (AudioTrimmerConfig) -> Void
    ) -> (inout State, Action) -> Effect<Action> {

        // This closure IS the reducer.
        // Signature: (inout State, Action) -> Effect<Action>
        //   inout State  — mutate state directly, no copy required
        //   Action       — what just happened
        //   Effect<Action> — what async work to run next (almost always .none here)
        return { state, action in
            switch action {

            // Sent on every keystroke in the TextField. Updates the text immediately.
            case .setTrackLengthText(let text):
                state.trackLengthText = text
                return .none

            // Sent when the TextField loses focus (user taps Done or moves away).
            // Clamps the value: below 5s → force "5", above 1800s → force "1800".
            case .validateTrackLength:
                let trimmed = state.trackLengthText.trimmingCharacters(in: .whitespaces)
                guard let value = Double(trimmed), value >= 5 else {
                    state.trackLengthText = "5"
                    state.trackLengthWarning = "Minimum track length is 5 seconds. Fallback to 5."
                    return .none
                }
                if value > 1800 {
                    state.trackLengthText = "1800"
                    state.trackLengthWarning = "Maximum track length is 30 minutes. Fallback to 1800."
                    return .none
                }
                state.trackLengthWarning = nil
                return .none

            case .addKeyTime:
                guard state.canAddKeyTime else { return .none }
                state.keyTimePoints.append(KeyTimePoint(percentage: 50))
                return .none

            case .removeKeyTime(let id):
                guard state.canRemoveKeyTime else { return .none }
                state.keyTimePoints.removeAll { $0.id == id }
                return .none

            case .setKeyTimePercentage(let id, let percentage):
                guard let index = state.keyTimePoints.firstIndex(where: { $0.id == id }) else { return .none }
                state.keyTimePoints[index].percentage = percentage
                return .none

            case .setTimelineLengthPercent(let value):
                state.timelineLengthPercent = value
                return .none

            // Sent when the user taps "Open Trimmer".
            // Flow: validate → build Config → call onSuccess.
            //
            // onSuccess(config) is called synchronously — not via the Effect system.
            // Even though it triggers external navigation (a side effect), it completes
            // instantly, so calling it directly is a pragmatic simplification.
            case .buildConfigTapped:
                state.validationError = nil

                // Inline validateTrackLength to ensure the stored text is a legal number
                // before we try to parse it below.
                let trimmed = state.trackLengthText.trimmingCharacters(in: .whitespaces)
                if let value = Double(trimmed), value >= 5 {
                    if value > 1800 {
                        state.trackLengthText = "1800"
                        state.trackLengthWarning = "Maximum track length is 30 minutes. Fallback to 1800."
                    } else {
                        state.trackLengthWarning = nil
                    }
                } else {
                    state.trackLengthText = "5"
                    state.trackLengthWarning = "Minimum track length is 5 seconds. Fallback to 5."
                }

                // After clamping above, trackLengthText is guaranteed to be a valid number,
                // so this guard should never fail in practice.
                let trackLengthStr = state.trackLengthText.trimmingCharacters(in: .whitespaces)
                guard let trackLength = Double(trackLengthStr), trackLength > 0 else {
                    state.validationError = "Track length must be a positive number."
                    return .none
                }

                // Deduplicate with Set, then sort.
                let percentages = Set(state.keyTimePoints.map { Double($0.percentage) }).sorted()
                guard !percentages.isEmpty else {
                    state.validationError = "At least one KeyTime point is required."
                    return .none
                }

                onSuccess(AudioTrimmerConfig(
                    trackLength: trackLength,
                    keyTimePercentages: Array(percentages),
                    timelineLengthPercentage: Double(state.timelineLengthPercent)
                ))
                return .none
            }
        }
    }
}
