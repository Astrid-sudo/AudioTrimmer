import Foundation

@Observable
final class AudioTrimmerViewModel<Engine: PlaybackEngineProtocol> {
    // MARK: - Dependencies

    @ObservationIgnored let config: AudioTrimmerConfig
    private(set) var waveformLayout: WaveformLayout
    let playback: Engine

    // MARK: - Selection State

    var waveformOffset: CGFloat = 0
    var dragStartOffset: CGFloat = 0
    var selectedKeyTimeIndex: Int?

    // MARK: - Init

    init(config: AudioTrimmerConfig, playback: Engine) {
        self.config = config
        self.waveformLayout = WaveformLayout(containerWidth: 0, timelineLengthPercentage: config.timelineLengthPercentage,
                                              barWidth: Sizing.waveformBarWidth, barSpacing: Sizing.waveformBarSpacing)
        self.playback = playback
        playback.syncToSelection(startTime: selectionStartTime)
    }

    // MARK: - Layout Update

    func updateContainerWidth(_ containerWidth: CGFloat) {
        guard containerWidth > 0, containerWidth != waveformLayout.containerWidth else { return }
        let prevPercentage = selectionStartPercentage
        waveformLayout = WaveformLayout(containerWidth: containerWidth, timelineLengthPercentage: config.timelineLengthPercentage,
                                        barWidth: Sizing.waveformBarWidth, barSpacing: Sizing.waveformBarSpacing)
        let newOffset = CGFloat(prevPercentage / 100.0) * totalWaveformWidth
        waveformOffset = clampOffset(newOffset)
        dragStartOffset = waveformOffset
    }

    // MARK: - Forwarded: Waveform Layout

    var waveformSamples: [CGFloat] { waveformLayout.samples }
    var barWidth: CGFloat { waveformLayout.barWidth }
    var barSpacing: CGFloat { waveformLayout.barSpacing }
    var totalWaveformWidth: CGFloat { waveformLayout.totalWidth }

    var waveformState: WaveformState {
        WaveformState(
            samples: waveformSamples,
            barWidth: barWidth,
            barSpacing: barSpacing,
            totalWidth: totalWaveformWidth,
            offset: waveformOffset,
            selectionStartTime: selectionStartTime,
            selectionEndTime: selectionEndTime,
            currentTime: currentTime,
            isOnKeyTime: isOnKeyTime
        )
    }

    // MARK: - Forwarded: Playback

    var currentTime: TimeInterval { playback.currentTime }
    var isPlaying: Bool { playback.isPlaying }

    func togglePlayPause() {
        playback.togglePlayPause(startTime: selectionStartTime, endTime: selectionEndTime)
    }

    func reset() { playback.reset(to: selectionStartTime) }

    // MARK: - Computed: Selection as Percentage

    var selectionStartPercentage: Double {
        guard totalWaveformWidth > 0 else { return 0 }
        return (Double(waveformOffset) / Double(totalWaveformWidth)) * 100.0
    }

    var selectionEndPercentage: Double {
        min(selectionStartPercentage + config.timelineLengthPercentage, 100.0)
    }

    var isOnKeyTime: Bool {
        selectedKeyTimeIndex != nil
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
        return (playback.currentTime / config.trackLength) * 100.0
    }

    // MARK: - Formatted Time Strings

    func formatTime(_ time: TimeInterval) -> String {
        Duration.seconds(time).formatted(.time(pattern: .minuteSecond))
    }

    var selectionStartFormatted: String { formatTime(selectionStartTime) }
    var selectionEndFormatted: String { formatTime(selectionEndTime) }
    var currentTimeFormatted: String { formatTime(playback.currentTime) }

    // MARK: - Drag Logic

    @ObservationIgnored private var wasPlayingBeforeDrag = false

    func onDragChanged(translation: CGFloat, containerWidth: CGFloat) {
        updateContainerWidth(containerWidth)
        if playback.isPlaying {
            wasPlayingBeforeDrag = true
            playback.pause()
        }
        let newOffset = dragStartOffset - translation
        waveformOffset = clampOffset(newOffset)
        selectedKeyTimeIndex = findMatchingKeyTimeIndex()
        playback.syncToSelection(startTime: selectionStartTime)
    }

    func onDragEnded(containerWidth: CGFloat) {
        dragStartOffset = waveformOffset
        if wasPlayingBeforeDrag {
            wasPlayingBeforeDrag = false
            playback.play(startTime: selectionStartTime, endTime: selectionEndTime)
        }
    }

    private func clampOffset(_ offset: CGFloat) -> CGFloat {
        min(max(offset, 0), waveformLayout.maxOffset)
    }

    // MARK: - KeyTime Logic

    private let keyTimeMatchTolerance = 2.0

    private func findMatchingKeyTimeIndex() -> Int? {
        config.keyTimePercentages.firstIndex { abs($0 - selectionStartPercentage) <= keyTimeMatchTolerance }
    }

    func selectKeyTime(at index: Int, containerWidth: CGFloat) {
        guard index >= 0, index < config.keyTimePercentages.count else { return }
        updateContainerWidth(containerWidth)

        let wasPlaying = playback.isPlaying
        if wasPlaying { playback.pause() }

        selectedKeyTimeIndex = index

        let percentage = config.keyTimePercentages[index]
        let targetOffset = CGFloat(percentage / 100.0) * totalWaveformWidth
        waveformOffset = clampOffset(targetOffset)
        dragStartOffset = waveformOffset
        playback.syncToSelection(startTime: selectionStartTime)

        if wasPlaying { playback.play(startTime: selectionStartTime, endTime: selectionEndTime) }
    }
}
