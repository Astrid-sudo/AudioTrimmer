import Testing
import Foundation
@testable import AudioTrimmer

@MainActor
struct AudioTrimmerViewModelTests {

    private let testContainerWidth: CGFloat = 390

    private func makeViewModel(
        trackLength: TimeInterval = 120,
        keyTimePercentages: [Double] = [10, 25, 50],
        timelineLengthPercentage: Double = 10
    ) -> AudioTrimmerViewModel<MockPlaybackEngine> {
        let vm = AudioTrimmerViewModel(
            config: AudioTrimmerConfig(
                trackLength: trackLength,
                keyTimePercentages: keyTimePercentages,
                timelineLengthPercentage: timelineLengthPercentage
            ),
            playback: MockPlaybackEngine()
        )
        vm.updateContainerWidth(testContainerWidth)
        return vm
    }

    // MARK: - Selection Percentage & Time

    @Test func onDragChanged_whenDraggedLeft_shouldIncreaseSelection() {
        let vm = makeViewModel(trackLength: 100, timelineLengthPercentage: 10)

        vm.onDragChanged(translation: -vm.totalWaveformWidth * 0.5, containerWidth: testContainerWidth)
        vm.onDragEnded(containerWidth: testContainerWidth)

        #expect(vm.selectionStartPercentage > 0)
        #expect(vm.selectionStartTime > 0)
        #expect(vm.selectionEndPercentage > vm.selectionStartPercentage)
        #expect(vm.selectionEndTime > vm.selectionStartTime)
    }

    @Test func selectionEndPercentage_whenDraggedPastEnd_shouldNotExceed100() {
        let vm = makeViewModel(timelineLengthPercentage: 30)

        vm.onDragChanged(translation: -vm.totalWaveformWidth * 2, containerWidth: testContainerWidth)
        vm.onDragEnded(containerWidth: testContainerWidth)

        #expect(vm.selectionEndPercentage <= 100.0)
    }

    // MARK: - KeyTime Matching

    @Test func isOnKeyTime_whenDraggedNearKeyTime_shouldBeTrue() {
        let vm = makeViewModel(keyTimePercentages: [50])

        let targetOffset = vm.totalWaveformWidth * 0.5
        vm.onDragChanged(translation: -targetOffset, containerWidth: testContainerWidth)

        #expect(vm.isOnKeyTime == true)
    }

    @Test func isOnKeyTime_whenDraggedAwayFromKeyTime_shouldBeFalse() {
        let vm = makeViewModel(keyTimePercentages: [50])

        let targetOffset = vm.totalWaveformWidth * 0.2
        vm.onDragChanged(translation: -targetOffset, containerWidth: testContainerWidth)

        #expect(vm.isOnKeyTime == false)
    }

    // MARK: - Select KeyTime

    @Test func selectKeyTime_whenSelectingSecond_shouldJumpToCorrectPercentage() {
        let vm = makeViewModel(trackLength: 200, keyTimePercentages: [10, 50, 80])

        vm.selectKeyTime(at: 1, containerWidth: testContainerWidth)

        #expect(vm.selectedKeyTimeIndex == 1)
        #expect(abs(vm.selectionStartPercentage - 50.0) < 3.0)
    }

    // MARK: - Reset

    @Test func reset_afterDragging_shouldReturnCurrentTimeToSelectionStart() {
        let vm = makeViewModel()

        vm.onDragChanged(translation: -vm.totalWaveformWidth * 0.3, containerWidth: testContainerWidth)
        vm.onDragEnded(containerWidth: testContainerWidth)
        let expectedStart = vm.selectionStartTime

        vm.reset()

        #expect(vm.currentTime == expectedStart)
    }

    // MARK: - Max Offset / Boundary Correctness

    @Test(arguments: [
        ("iPhone-like", CGFloat(311)),
        ("iPad-like",   CGFloat(960)),
    ])
    func atMaxOffset_selectionShouldReach100AndKeepFullWidth(label: String, containerWidth: CGFloat) {
        let timelineLengthPercentage = 10.0
        let vm = AudioTrimmerViewModel(
            config: AudioTrimmerConfig(
                trackLength: 120,
                keyTimePercentages: [50],
                timelineLengthPercentage: timelineLengthPercentage
            ),
            playback: MockPlaybackEngine()
        )
        vm.updateContainerWidth(containerWidth)

        vm.onDragChanged(translation: -vm.totalWaveformWidth * 2, containerWidth: containerWidth)

        #expect(vm.selectionEndPercentage <= 100.0)
        let windowWidth = vm.selectionEndPercentage - vm.selectionStartPercentage
        #expect(abs(windowWidth - timelineLengthPercentage) < 0.5,
                "[\(label)] window should be ~\(timelineLengthPercentage)% but got \(windowWidth)%")
    }

    @Test(arguments: [
        ("iPhone-like", CGFloat(311)),
        ("iPad-like",   CGFloat(960)),
    ])
    func windowWidthRatio_shouldMatchTimelineLengthPercentage(label: String, containerWidth: CGFloat) {
        let timelineLengthPercentage = 10.0
        let vm = AudioTrimmerViewModel(
            config: AudioTrimmerConfig(
                trackLength: 120,
                keyTimePercentages: [],
                timelineLengthPercentage: timelineLengthPercentage
            ),
            playback: MockPlaybackEngine()
        )
        vm.updateContainerWidth(containerWidth)

        let windowWidth = containerWidth * Sizing.selectionWindowRatio
        guard vm.totalWaveformWidth > 0 else { return }
        let ratio = Double(windowWidth / vm.totalWaveformWidth) * 100.0

        #expect(abs(ratio - timelineLengthPercentage) < 0.5,
                "[\(label)] windowWidth/totalWidth should be ~\(timelineLengthPercentage)% but got \(ratio)%")
    }

    @Test func atMaxOffset_selectionStartTime_shouldDisplayCorrectSeconds() {
        let trackLength = 120.0
        let timelineLengthPercentage = 10.0
        let iPhoneContainerWidth: CGFloat = 311
        let vm = AudioTrimmerViewModel(
            config: AudioTrimmerConfig(
                trackLength: trackLength,
                keyTimePercentages: [],
                timelineLengthPercentage: timelineLengthPercentage
            ),
            playback: MockPlaybackEngine()
        )
        vm.updateContainerWidth(iPhoneContainerWidth)

        vm.onDragChanged(translation: -vm.totalWaveformWidth * 2, containerWidth: iPhoneContainerWidth)

        let expectedStartTime = trackLength * (1.0 - timelineLengthPercentage / 100.0)
        #expect(abs(vm.selectionStartTime - expectedStartTime) < 1.0,
                "selectionStartTime should be ~\(expectedStartTime)s but got \(vm.selectionStartTime)s")
    }

    // MARK: - Format Time

    @Test(arguments: zip(
        [0.0, 65.0, 3600.0, 125.0],
        ["0:00", "1:05", "60:00", "2:05"]
    ))
    func formatTime_shouldDisplayCorrectly(input: Double, expected: String) {
        let vm = makeViewModel()

        #expect(vm.formatTime(input) == expected)
    }
}
