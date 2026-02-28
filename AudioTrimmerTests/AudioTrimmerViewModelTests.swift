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
    ) -> AudioTrimmerViewModel {
        let vm = AudioTrimmerViewModel(config: AudioTrimmerConfig(
            trackLength: trackLength,
            keyTimePercentages: keyTimePercentages,
            timelineLengthPercentage: timelineLengthPercentage
        ))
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
