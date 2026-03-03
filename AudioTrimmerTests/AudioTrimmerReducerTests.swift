import Testing
import Foundation
@testable import AudioTrimmer

@MainActor
struct AudioTrimmerReducerTests {

    private let testContainerWidth: CGFloat = 390

    private func makeState(
        trackLength: TimeInterval = 120,
        keyTimePercentages: [Double] = [10, 25, 50],
        timelineLengthPercentage: Double = 10,
        containerWidth: CGFloat? = nil
    ) -> AudioTrimmerFeature.State {
        let width = containerWidth ?? testContainerWidth
        var state = AudioTrimmerFeature.State(
            config: AudioTrimmerConfig(
                trackLength: trackLength,
                keyTimePercentages: keyTimePercentages,
                timelineLengthPercentage: timelineLengthPercentage
            ),
            waveformLayout: WaveformLayout(
                containerWidth: 0,
                timelineLengthPercentage: timelineLengthPercentage,
                barWidth: Sizing.waveformBarWidth,
                barSpacing: Sizing.waveformBarSpacing
            )
        )
        let reducer = AudioTrimmerFeature.reducer(engine: MockPlaybackEngine())
        _ = reducer(&state, .containerWidthChanged(width))
        return state
    }

    // MARK: - Selection Percentage & Time

    @Test func onDragChanged_whenDraggedLeft_shouldIncreaseSelection() {
        var state = makeState(trackLength: 100, timelineLengthPercentage: 10)
        let reducer = AudioTrimmerFeature.reducer(engine: MockPlaybackEngine())

        _ = reducer(&state, .dragChanged(-state.waveformLayout.totalWidth * 0.5))
        _ = reducer(&state, .dragEnded)

        #expect(state.selectionStartPercentage > 0)
        #expect(state.selectionStartTime > 0)
        #expect(state.selectionEndPercentage > state.selectionStartPercentage)
        #expect(state.selectionEndTime > state.selectionStartTime)
    }

    @Test func selectionEndPercentage_whenDraggedPastEnd_shouldNotExceed100() {
        var state = makeState(timelineLengthPercentage: 30)
        let reducer = AudioTrimmerFeature.reducer(engine: MockPlaybackEngine())

        _ = reducer(&state, .dragChanged(-state.waveformLayout.totalWidth * 2))
        _ = reducer(&state, .dragEnded)

        #expect(state.selectionEndPercentage <= 100.0)
    }

    // MARK: - KeyTime Matching

    @Test func isOnKeyTime_whenDraggedNearKeyTime_shouldBeTrue() {
        var state = makeState(keyTimePercentages: [50])
        let reducer = AudioTrimmerFeature.reducer(engine: MockPlaybackEngine())

        let targetOffset = state.waveformLayout.totalWidth * 0.5
        _ = reducer(&state, .dragChanged(-targetOffset))

        #expect(state.isOnKeyTime == true)
    }

    @Test func isOnKeyTime_whenDraggedAwayFromKeyTime_shouldBeFalse() {
        var state = makeState(keyTimePercentages: [50])
        let reducer = AudioTrimmerFeature.reducer(engine: MockPlaybackEngine())

        let targetOffset = state.waveformLayout.totalWidth * 0.2
        _ = reducer(&state, .dragChanged(-targetOffset))

        #expect(state.isOnKeyTime == false)
    }

    // MARK: - Select KeyTime

    @Test func selectKeyTime_whenSelectingSecond_shouldJumpToCorrectPercentage() {
        var state = makeState(trackLength: 200, keyTimePercentages: [10, 50, 80])
        let reducer = AudioTrimmerFeature.reducer(engine: MockPlaybackEngine())

        _ = reducer(&state, .selectKeyTime(1))

        #expect(state.selectedKeyTimeIndex == 1)
        let tolerance = 3.0
        #expect(abs(state.selectionStartPercentage - 50.0) < tolerance)
    }

    // MARK: - Reset

    @Test func reset_afterDragging_shouldReturnCurrentTimeToSelectionStart() {
        var state = makeState()
        let reducer = AudioTrimmerFeature.reducer(engine: MockPlaybackEngine())

        _ = reducer(&state, .dragChanged(-state.waveformLayout.totalWidth * 0.3))
        _ = reducer(&state, .dragEnded)
        let expectedStart = state.selectionStartTime

        _ = reducer(&state, .reset)

        #expect(state.currentTime == expectedStart)
    }

    // MARK: - Max Offset / Boundary Correctness

    @Test(arguments: [
        ("iPhone-like", CGFloat(311)),
        ("iPad-like",   CGFloat(960)),
    ])
    func atMaxOffset_selectionShouldReach100AndKeepFullWidth(label: String, containerWidth: CGFloat) {
        let timelineLengthPercentage = 10.0
        var state = makeState(
            trackLength: 120,
            keyTimePercentages: [50],
            timelineLengthPercentage: timelineLengthPercentage,
            containerWidth: containerWidth
        )
        let reducer = AudioTrimmerFeature.reducer(engine: MockPlaybackEngine())

        _ = reducer(&state, .dragChanged(-state.waveformLayout.totalWidth * 2))

        #expect(state.selectionEndPercentage <= 100.0)
        let windowWidth = state.selectionEndPercentage - state.selectionStartPercentage
        let tolerance = 0.5
        #expect(abs(windowWidth - timelineLengthPercentage) < tolerance,
                "[\(label)] window should be ~\(timelineLengthPercentage)% but got \(windowWidth)%")
    }

    @Test(arguments: [
        ("iPhone-like", CGFloat(311)),
        ("iPad-like",   CGFloat(960)),
    ])
    func windowWidthRatio_shouldMatchTimelineLengthPercentage(label: String, containerWidth: CGFloat) {
        let timelineLengthPercentage = 10.0
        let state = makeState(
            trackLength: 120,
            keyTimePercentages: [],
            timelineLengthPercentage: timelineLengthPercentage,
            containerWidth: containerWidth
        )
        let windowWidth = containerWidth * Sizing.selectionWindowRatio
        guard state.waveformLayout.totalWidth > 0 else { return }
        let ratio = Double(windowWidth / state.waveformLayout.totalWidth) * 100.0
        let tolerance = 0.5
        #expect(abs(ratio - timelineLengthPercentage) < tolerance,
                "[\(label)] windowWidth/totalWidth should be ~\(timelineLengthPercentage)% but got \(ratio)%")
    }

    @Test func atMaxOffset_selectionStartTime_shouldDisplayCorrectSeconds() {
        let trackLength = 120.0
        let timelineLengthPercentage = 10.0
        let iPhoneContainerWidth: CGFloat = 311
        var state = makeState(
            trackLength: trackLength,
            keyTimePercentages: [],
            timelineLengthPercentage: timelineLengthPercentage,
            containerWidth: iPhoneContainerWidth
        )
        let reducer = AudioTrimmerFeature.reducer(engine: MockPlaybackEngine())

        _ = reducer(&state, .dragChanged(-state.waveformLayout.totalWidth * 2))

        let expectedStartTime = trackLength * (1.0 - timelineLengthPercentage / 100.0)
        let tolerance = 1.0
        #expect(abs(state.selectionStartTime - expectedStartTime) < tolerance,
                "selectionStartTime should be ~\(expectedStartTime)s but got \(state.selectionStartTime)s")
    }
}
