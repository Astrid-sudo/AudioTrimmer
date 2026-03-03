import Foundation

enum SettingsFeature {

    struct State {
        var trackLengthText: String = "120"
        var keyTimePoints: [KeyTimePoint] = [10, 25, 40, 60].map { KeyTimePoint(percentage: $0) }
        var timelineLengthPercent: Int = 10
        var validationError: String?
        var trackLengthWarning: String?

        var canAddKeyTime: Bool { keyTimePoints.count < 5 }
        var canRemoveKeyTime: Bool { keyTimePoints.count > 1 }
    }

    enum Action {
        case setTrackLengthText(String)
        case validateTrackLength
        case addKeyTime
        case removeKeyTime(id: UUID)
        case setKeyTimePercentage(id: UUID, percentage: Int)
        case setTimelineLengthPercent(Int)
        case buildConfigTapped
    }

    static func reducer(
        onSuccess: @escaping (AudioTrimmerConfig) -> Void
    ) -> (inout State, Action) -> Effect<Action> {
        return { state, action in
            switch action {
            case .setTrackLengthText(let text):
                state.trackLengthText = text
                return .none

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

            case .buildConfigTapped:
                state.validationError = nil

                // Inline validateTrackLength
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

                let trackLengthStr = state.trackLengthText.trimmingCharacters(in: .whitespaces)
                guard let trackLength = Double(trackLengthStr), trackLength > 0 else {
                    state.validationError = "Track length must be a positive number."
                    return .none
                }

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
