import Foundation

@Observable
final class SettingsViewModel {
    var trackLengthText: String = "120"
    var keyTimePointsText: String = "10, 25, 40, 60, 80"
    var timelineLengthText: String = "10"

    var validationError: String?

    func buildConfig() -> AudioTrimmerConfig? {
        validationError = nil

        guard let trackLength = Double(trackLengthText.trimmingCharacters(in: .whitespaces)),
              trackLength > 0 else {
            validationError = "Track length must be a positive number."
            return nil
        }

        let percentages = keyTimePointsText
            .split(separator: ",")
            .compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }

        guard !percentages.isEmpty else {
            validationError = "Enter at least one KeyTime percentage."
            return nil
        }

        for p in percentages {
            guard p >= 0, p <= 100 else {
                validationError = "KeyTime values must be between 0 and 100."
                return nil
            }
        }

        let timelineLength: Double
        if let value = Double(timelineLengthText.trimmingCharacters(in: .whitespaces)),
           value > 0, value <= 100 {
            timelineLength = value
        } else {
            timelineLength = 10
        }

        return AudioTrimmerConfig(
            trackLength: trackLength,
            keyTimePercentages: percentages.sorted(),
            timelineLengthPercentage: timelineLength
        )
    }
}
