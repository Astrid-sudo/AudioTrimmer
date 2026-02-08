import Testing
@testable import AudioTrimmer

@MainActor
struct SettingsViewModelTests {

    // MARK: - Track Length Validation

    @Test func validateTrackLength_whenTooShort_shouldFallBackToMinimum() {
        let vm = SettingsViewModel()
        vm.trackLengthText = "2"

        vm.validateTrackLength()

        #expect(vm.trackLengthText == "5")
        #expect(vm.trackLengthWarning != nil)
    }

    @Test func validateTrackLength_whenTooLong_shouldFallBackToMaximum() {
        let vm = SettingsViewModel()
        vm.trackLengthText = "9999"

        vm.validateTrackLength()

        #expect(vm.trackLengthText == "1800")
        #expect(vm.trackLengthWarning != nil)
    }

    @Test func validateTrackLength_whenValid_shouldHaveNoWarning() {
        let vm = SettingsViewModel()
        vm.trackLengthText = "60"

        vm.validateTrackLength()

        #expect(vm.trackLengthText == "60")
        #expect(vm.trackLengthWarning == nil)
    }

    // MARK: - KeyTime Add / Remove Constraints

    @Test func addKeyTime_whenAlreadyFive_shouldNotAdd() {
        let vm = SettingsViewModel()
        vm.keyTimePoints = (1...5).map { KeyTimePoint(percentage: $0 * 10) }

        vm.addKeyTime()

        #expect(vm.canAddKeyTime == false)
        #expect(vm.keyTimePoints.count == 5)
    }

    @Test func removeKeyTime_whenOnlyOneRemaining_shouldNotRemove() {
        let vm = SettingsViewModel()
        let singlePoint = KeyTimePoint(percentage: 50)
        vm.keyTimePoints = [singlePoint]

        vm.removeKeyTime(id: singlePoint.id)

        #expect(vm.canRemoveKeyTime == false)
        #expect(vm.keyTimePoints.count == 1)
    }

    // MARK: - Build Config

    @Test func buildConfig_whenDuplicateKeyTimes_shouldDeduplicateAndSort() {
        let vm = SettingsViewModel()
        vm.keyTimePoints = [30, 10, 30, 50].map { KeyTimePoint(percentage: $0) }
        vm.trackLengthText = "120"

        let config = vm.buildConfig()

        #expect(config != nil)
        #expect(config?.keyTimePercentages == [10, 30, 50])
    }

    @Test func buildConfig_whenValidInputs_shouldReturnCorrectConfig() {
        let vm = SettingsViewModel()
        vm.trackLengthText = "90"
        vm.keyTimePoints = [20, 60].map { KeyTimePoint(percentage: $0) }
        vm.timelineLengthPercent = 15

        let config = vm.buildConfig()

        #expect(config != nil)
        #expect(config?.trackLength == 90)
        #expect(config?.timelineLengthPercentage == 15)
    }
}
