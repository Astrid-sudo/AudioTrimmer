import Testing
@testable import AudioTrimmer

@MainActor
struct SettingsReducerTests {

    private func makeReducer(
        onSuccess: @escaping (AudioTrimmerConfig) -> Void = { _ in }
    ) -> (inout SettingsFeature.State, SettingsFeature.Action) -> Effect<SettingsFeature.Action> {
        SettingsFeature.reducer(onSuccess: onSuccess)
    }

    // MARK: - Track Length Validation

    @Test func validateTrackLength_whenTooShort_shouldFallBackToMinimum() {
        var state = SettingsFeature.State()
        state.trackLengthText = "2"
        let reducer = makeReducer()

        _ = reducer(&state, .validateTrackLength)

        #expect(state.trackLengthText == "5")
        #expect(state.trackLengthWarning != nil)
    }

    @Test func validateTrackLength_whenTooLong_shouldFallBackToMaximum() {
        var state = SettingsFeature.State()
        state.trackLengthText = "9999"
        let reducer = makeReducer()

        _ = reducer(&state, .validateTrackLength)

        #expect(state.trackLengthText == "1800")
        #expect(state.trackLengthWarning != nil)
    }

    @Test func validateTrackLength_whenValid_shouldHaveNoWarning() {
        var state = SettingsFeature.State()
        state.trackLengthText = "60"
        let reducer = makeReducer()

        _ = reducer(&state, .validateTrackLength)

        #expect(state.trackLengthText == "60")
        #expect(state.trackLengthWarning == nil)
    }

    // MARK: - KeyTime Add / Remove Constraints

    @Test func addKeyTime_whenAlreadyFive_shouldNotAdd() {
        var state = SettingsFeature.State()
        state.keyTimePoints = (1...5).map { KeyTimePoint(percentage: $0 * 10) }
        let reducer = makeReducer()

        _ = reducer(&state, .addKeyTime)

        #expect(state.canAddKeyTime == false)
        #expect(state.keyTimePoints.count == 5)
    }

    @Test func removeKeyTime_whenOnlyOneRemaining_shouldNotRemove() {
        var state = SettingsFeature.State()
        let singlePoint = KeyTimePoint(percentage: 50)
        state.keyTimePoints = [singlePoint]
        let reducer = makeReducer()

        _ = reducer(&state, .removeKeyTime(id: singlePoint.id))

        #expect(state.canRemoveKeyTime == false)
        #expect(state.keyTimePoints.count == 1)
    }

    // MARK: - Build Config

    @Test func buildConfigTapped_whenDuplicateKeyTimes_shouldDeduplicateAndSort() {
        var state = SettingsFeature.State()
        state.keyTimePoints = [30, 10, 30, 50].map { KeyTimePoint(percentage: $0) }
        state.trackLengthText = "120"
        var receivedConfig: AudioTrimmerConfig?
        let reducer = makeReducer(onSuccess: { receivedConfig = $0 })

        _ = reducer(&state, .buildConfigTapped)

        #expect(receivedConfig != nil)
        #expect(receivedConfig?.keyTimePercentages == [10, 30, 50])
    }

    @Test func buildConfigTapped_whenValidInputs_shouldReturnCorrectConfig() {
        var state = SettingsFeature.State()
        state.trackLengthText = "90"
        state.keyTimePoints = [20, 60].map { KeyTimePoint(percentage: $0) }
        state.timelineLengthPercent = 15
        var receivedConfig: AudioTrimmerConfig?
        let reducer = makeReducer(onSuccess: { receivedConfig = $0 })

        _ = reducer(&state, .buildConfigTapped)

        #expect(receivedConfig != nil)
        #expect(receivedConfig?.trackLength == 90)
        #expect(receivedConfig?.timelineLengthPercentage == 15)
    }
}
