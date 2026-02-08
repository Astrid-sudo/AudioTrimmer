import Foundation

struct KeyTimePoint: Identifiable {
    let id = UUID()
    var percentage: Int
}

@Observable
final class SettingsViewModel {
    var trackLengthText: String = "120"
    var keyTimePoints: [KeyTimePoint] = [10, 25, 40, 60].map { KeyTimePoint(percentage: $0) }
    var timelineLengthPercent: Int = 10

    var validationError: String?
    var trackLengthWarning: String?

    func validateTrackLength() {
        let trimmed = trackLengthText.trimmingCharacters(in: .whitespaces)
        guard let value = Double(trimmed), value >= 5 else {
            trackLengthText = "5"
            trackLengthWarning = "Minimum track length is 5 seconds. Fallback to 5."
            return
        }
        if value > 1800 {
            trackLengthText = "1800"
            trackLengthWarning = "Maximum track length is 30 minutes. Fallback to 1800."
            return
        }
        trackLengthWarning = nil
    }

    var canAddKeyTime: Bool { keyTimePoints.count < 5 }
    var canRemoveKeyTime: Bool { keyTimePoints.count > 1 }

    func addKeyTime() {
        guard canAddKeyTime else { return }
        keyTimePoints.append(KeyTimePoint(percentage: 50))
    }

    func removeKeyTime(id: UUID) {
        guard canRemoveKeyTime else { return }
        keyTimePoints.removeAll { $0.id == id }
    }

    func buildConfig() -> AudioTrimmerConfig? {
        validationError = nil
        validateTrackLength()

        guard let trackLength = Double(trackLengthText.trimmingCharacters(in: .whitespaces)),
              trackLength > 0 else {
            validationError = "Track length must be a positive number."
            return nil
        }

        let percentages = Set(keyTimePoints.map { Double($0.percentage) }).sorted()

        guard !percentages.isEmpty else {
            validationError = "At least one KeyTime point is required."
            return nil
        }

        return AudioTrimmerConfig(
            trackLength: trackLength,
            keyTimePercentages: Array(percentages),
            timelineLengthPercentage: Double(timelineLengthPercent)
        )
    }
}
