import Foundation

@Observable
final class AudioTrimmerViewModel {
    // MARK: - Dependencies

    @ObservationIgnored let config: AudioTrimmerConfig
    @ObservationIgnored let waveformLayout: WaveformLayout
    let playback: PlaybackEngine

    // MARK: - Selection State

    var waveformOffset: CGFloat = 0
    var dragStartOffset: CGFloat = 0
    var selectedKeyTimeIndex: Int?

    // MARK: - Init

    init(config: AudioTrimmerConfig) {
        self.config = config
        self.waveformLayout = WaveformLayout(
            samples: (0..<300).map { _ in CGFloat.random(in: 0.1...1.0) }
        )

        let playbackEngine = PlaybackEngine(selectionBounds: { (.zero, .zero) })
        self.playback = playbackEngine

        // Re-bind selectionBounds now that self is available
        let vm = self
        playbackEngine.updateBounds { [weak vm] in
            guard let vm else { return (0, 0) }
            return (vm.selectionStartTime, vm.selectionEndTime)
        }
        playback.syncToSelection()
    }

    // MARK: - Forwarded: Waveform Layout

    var waveformSamples: [CGFloat] { waveformLayout.samples }
    var barWidth: CGFloat { waveformLayout.barWidth }
    var barSpacing: CGFloat { waveformLayout.barSpacing }
    var totalWaveformWidth: CGFloat { waveformLayout.totalWidth }

    func selectionWindowWidth(containerWidth: CGFloat) -> CGFloat {
        waveformLayout.selectionWindowWidth(containerWidth: containerWidth)
    }

    func maxOffset(containerWidth: CGFloat) -> CGFloat {
        waveformLayout.maxOffset(containerWidth: containerWidth)
    }

    // MARK: - Forwarded: Playback

    var currentTime: TimeInterval { playback.currentTime }
    var isPlaying: Bool { playback.isPlaying }

    func togglePlayPause() { playback.togglePlayPause() }

    func reset() { playback.reset() }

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
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var selectionStartFormatted: String { formatTime(selectionStartTime) }
    var selectionEndFormatted: String { formatTime(selectionEndTime) }
    var currentTimeFormatted: String { formatTime(playback.currentTime) }

    // MARK: - Drag Logic

    @ObservationIgnored private var wasPlayingBeforeDrag = false

    func onDragChanged(translation: CGFloat, containerWidth: CGFloat) {
        if playback.isPlaying {
            wasPlayingBeforeDrag = true
            playback.pause()
        }
        let newOffset = dragStartOffset - translation
        waveformOffset = clampOffset(newOffset, containerWidth: containerWidth)
        selectedKeyTimeIndex = findMatchingKeyTimeIndex()
        playback.syncToSelection()
    }

    func onDragEnded(containerWidth: CGFloat) {
        dragStartOffset = waveformOffset
        if wasPlayingBeforeDrag {
            wasPlayingBeforeDrag = false
            playback.play()
        }
    }

    private func clampOffset(_ offset: CGFloat, containerWidth: CGFloat) -> CGFloat {
        min(max(offset, 0), waveformLayout.maxOffset(containerWidth: containerWidth))
    }

    // MARK: - KeyTime Logic

    private func findMatchingKeyTimeIndex() -> Int? {
        let tolerance = 2.0
        return config.keyTimePercentages.firstIndex { abs($0 - selectionStartPercentage) <= tolerance }
    }

    func selectKeyTime(at index: Int, containerWidth: CGFloat) {
        guard index >= 0, index < config.keyTimePercentages.count else { return }

        let wasPlaying = playback.isPlaying
        if wasPlaying { playback.pause() }

        selectedKeyTimeIndex = index

        let percentage = config.keyTimePercentages[index]
        let targetOffset = CGFloat(percentage / 100.0) * totalWaveformWidth
        waveformOffset = clampOffset(targetOffset, containerWidth: containerWidth)
        dragStartOffset = waveformOffset
        playback.syncToSelection()

        if wasPlaying { playback.play() }
    }
}
