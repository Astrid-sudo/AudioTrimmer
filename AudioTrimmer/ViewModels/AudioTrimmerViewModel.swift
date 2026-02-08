import Foundation

@Observable
final class AudioTrimmerViewModel {
    // MARK: - Config (immutable)

    @ObservationIgnored let config: AudioTrimmerConfig
    @ObservationIgnored let waveformSamples: [CGFloat]

    // MARK: - Selection State

    var waveformOffset: CGFloat = 0
    var dragStartOffset: CGFloat = 0
    var selectedKeyTimeIndex: Int?

    // MARK: - Playback State

    var currentTime: TimeInterval = 0
    var isPlaying: Bool = false

    @ObservationIgnored private var timer: Timer?

    // MARK: - Layout Constants

    @ObservationIgnored let barWidth: CGFloat = 3
    @ObservationIgnored let barSpacing: CGFloat = 2

    // MARK: - Init

    init(config: AudioTrimmerConfig) {
        self.config = config
        self.waveformSamples = (0..<300).map { _ in CGFloat.random(in: 0.1...1.0) }
        self.currentTime = selectionStartTime
    }

    // MARK: - Computed: Waveform Geometry

    var totalWaveformWidth: CGFloat {
        CGFloat(waveformSamples.count) * (barWidth + barSpacing)
    }

    func selectionWindowWidth(containerWidth: CGFloat) -> CGFloat {
        containerWidth / 3
    }

    func maxOffset(containerWidth: CGFloat) -> CGFloat {
        let windowWidth = selectionWindowWidth(containerWidth: containerWidth)
        return max(totalWaveformWidth - windowWidth, 0)
    }

    // MARK: - Computed: Selection as Percentage

    var selectionStartPercentage: Double {
        guard totalWaveformWidth > 0 else { return 0 }
        return (Double(waveformOffset) / Double(totalWaveformWidth)) * 100.0
    }

    var isOnKeyTime: Bool {
        selectedKeyTimeIndex != nil
    }

    private func findMatchingKeyTimeIndex() -> Int? {
        let tolerance = 2.0
        return config.keyTimePercentages.firstIndex { abs($0 - selectionStartPercentage) <= tolerance }
    }

    var selectionEndPercentage: Double {
        return min(selectionStartPercentage + config.timelineLengthPercentage, 100.0)
    }

    // MARK: - Computed: Selection as Time

    var selectionStartTime: TimeInterval {
        config.trackLength * selectionStartPercentage / 100.0
    }

    var selectionEndTime: TimeInterval {
        config.trackLength * selectionEndPercentage / 100.0
    }

    var currentTimePercentage: Double {
        guard config.trackLength > 0 else { return 0 }
        return (currentTime / config.trackLength) * 100.0
    }

    // MARK: - Formatted Time Strings

    func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var selectionStartFormatted: String { formatTime(selectionStartTime) }
    var selectionEndFormatted: String { formatTime(selectionEndTime) }
    var currentTimeFormatted: String { formatTime(currentTime) }

    // MARK: - Drag Logic

    @ObservationIgnored private var wasPlayingBeforeDrag = false

    func onDragChanged(translation: CGFloat, containerWidth: CGFloat) {
        if isPlaying {
            wasPlayingBeforeDrag = true
            pause()
        }
        let newOffset = dragStartOffset - translation
        waveformOffset = clampOffset(newOffset, containerWidth: containerWidth)
        selectedKeyTimeIndex = findMatchingKeyTimeIndex()
        currentTime = selectionStartTime
    }

    func onDragEnded(containerWidth: CGFloat) {
        dragStartOffset = waveformOffset
        if wasPlayingBeforeDrag {
            wasPlayingBeforeDrag = false
            play()
        }
    }

    private func clampOffset(_ offset: CGFloat, containerWidth: CGFloat) -> CGFloat {
        min(max(offset, 0), maxOffset(containerWidth: containerWidth))
    }

    private func updateSelectionAfterMove() {
        if !isPlaying {
            currentTime = selectionStartTime
        }
    }

    // MARK: - Playback Logic

    private let tickInterval: TimeInterval = 0.05

    func play() {
        guard !isPlaying else { return }
        isPlaying = true
        timer = Timer.scheduledTimer(withTimeInterval: tickInterval, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    func pause() {
        isPlaying = false
        timer?.invalidate()
        timer = nil
    }

    func reset() {
        pause()
        currentTime = selectionStartTime
    }

    func togglePlayPause() {
        isPlaying ? pause() : play()
    }

    private func tick() {
        currentTime += tickInterval
        if currentTime >= selectionEndTime {
            currentTime = selectionStartTime
        }
    }

    // MARK: - KeyTime Tap Logic

    func selectKeyTime(at index: Int, containerWidth: CGFloat) {
        guard index >= 0, index < config.keyTimePercentages.count else { return }

        let wasPlaying = isPlaying
        if wasPlaying { pause() }

        selectedKeyTimeIndex = index

        let percentage = config.keyTimePercentages[index]
        let targetOffset = CGFloat(percentage / 100.0) * totalWaveformWidth
        waveformOffset = clampOffset(targetOffset, containerWidth: containerWidth)
        dragStartOffset = waveformOffset
        currentTime = selectionStartTime

        if wasPlaying { play() }
    }
}
