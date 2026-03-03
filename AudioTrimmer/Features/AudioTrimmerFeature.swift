import Foundation

enum AudioTrimmerFeature {

    struct State {
        let config: AudioTrimmerConfig
        var waveformLayout: WaveformLayout
        var waveformOffset: CGFloat = 0
        var dragStartOffset: CGFloat = 0
        var selectedKeyTimeIndex: Int?
        var wasPlayingBeforeDrag: Bool = false
        var currentTime: TimeInterval = 0
        var isPlaying: Bool = false

        // MARK: - Computed: Percentages

        var selectionStartPercentage: Double {
            guard waveformLayout.totalWidth > 0 else { return 0 }
            return (Double(waveformOffset) / Double(waveformLayout.totalWidth)) * 100.0
        }

        var selectionEndPercentage: Double {
            min(selectionStartPercentage + config.timelineLengthPercentage, 100.0)
        }

        var isOnKeyTime: Bool { selectedKeyTimeIndex != nil }

        // MARK: - Computed: Time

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

        // MARK: - Computed: Formatted Strings

        private func formatTime(_ time: TimeInterval) -> String {
            Duration.seconds(time).formatted(.time(pattern: .minuteSecond))
        }

        var selectionStartFormatted: String { formatTime(selectionStartTime) }
        var selectionEndFormatted: String { formatTime(selectionEndTime) }
        var currentTimeFormatted: String { formatTime(currentTime) }

        // MARK: - Computed: Waveform

        var waveformState: WaveformState {
            WaveformState(
                samples: waveformLayout.samples,
                barWidth: waveformLayout.barWidth,
                barSpacing: waveformLayout.barSpacing,
                totalWidth: waveformLayout.totalWidth,
                offset: waveformOffset,
                selectionStartTime: selectionStartTime,
                selectionEndTime: selectionEndTime,
                currentTime: currentTime,
                isOnKeyTime: isOnKeyTime
            )
        }

        var containerWidth: CGFloat { waveformLayout.containerWidth }
    }

    enum Action {
        case containerWidthChanged(CGFloat)
        case dragChanged(CGFloat)
        case dragEnded
        case selectKeyTime(Int)
        case togglePlayPause
        case reset
        case playbackTick
        case onDisappear
    }

    static func reducer<Engine: PlaybackEngineProtocol>(
        engine: Engine
    ) -> (inout State, Action) -> Effect<Action> {
        return { state, action in
            switch action {
            case .containerWidthChanged(let width):
                guard width > 0, width != state.waveformLayout.containerWidth else { return .none }
                let prevPercentage = state.selectionStartPercentage
                state.waveformLayout = WaveformLayout(
                    containerWidth: width,
                    timelineLengthPercentage: state.config.timelineLengthPercentage,
                    barWidth: Sizing.waveformBarWidth,
                    barSpacing: Sizing.waveformBarSpacing
                )
                let newOffset = CGFloat(prevPercentage / 100.0) * state.waveformLayout.totalWidth
                state.waveformOffset = clampOffset(newOffset, maxOffset: state.waveformLayout.maxOffset)
                state.dragStartOffset = state.waveformOffset
                return .none

            case .dragChanged(let translation):
                if state.isPlaying {
                    state.wasPlayingBeforeDrag = true
                    state.isPlaying = false
                    engine.pause()
                }
                let newOffset = state.dragStartOffset - translation
                state.waveformOffset = clampOffset(newOffset, maxOffset: state.waveformLayout.maxOffset)
                state.selectedKeyTimeIndex = findMatchingKeyTimeIndex(in: state)
                state.currentTime = state.selectionStartTime
                engine.syncToSelection(startTime: state.selectionStartTime)
                return .cancel(id: "playback")

            case .dragEnded:
                state.dragStartOffset = state.waveformOffset
                if state.wasPlayingBeforeDrag {
                    state.wasPlayingBeforeDrag = false
                    state.isPlaying = true
                    engine.play(startTime: state.selectionStartTime, endTime: state.selectionEndTime)
                    return makeTickEffect()
                }
                return .none

            case .selectKeyTime(let index):
                guard index >= 0, index < state.config.keyTimePercentages.count else { return .none }
                let wasPlaying = state.isPlaying
                if wasPlaying {
                    state.isPlaying = false
                    engine.pause()
                }
                state.selectedKeyTimeIndex = index
                let percentage = state.config.keyTimePercentages[index]
                let targetOffset = CGFloat(percentage / 100.0) * state.waveformLayout.totalWidth
                state.waveformOffset = clampOffset(targetOffset, maxOffset: state.waveformLayout.maxOffset)
                state.dragStartOffset = state.waveformOffset
                state.currentTime = state.selectionStartTime
                engine.syncToSelection(startTime: state.selectionStartTime)
                if wasPlaying {
                    state.isPlaying = true
                    engine.play(startTime: state.selectionStartTime, endTime: state.selectionEndTime)
                    return makeTickEffect()
                }
                return .none

            case .togglePlayPause:
                if state.isPlaying {
                    state.isPlaying = false
                    engine.pause()
                    return .cancel(id: "playback")
                } else {
                    state.isPlaying = true
                    engine.play(startTime: state.selectionStartTime, endTime: state.selectionEndTime)
                    return makeTickEffect()
                }

            case .reset:
                state.isPlaying = false
                state.currentTime = state.selectionStartTime
                engine.reset(to: state.selectionStartTime)
                return .cancel(id: "playback")

            case .playbackTick:
                state.currentTime += 0.05
                if state.currentTime >= state.selectionEndTime {
                    state.currentTime = state.selectionStartTime
                }
                return .none

            case .onDisappear:
                state.isPlaying = false
                state.currentTime = state.selectionStartTime
                engine.reset(to: state.selectionStartTime)
                return .cancel(id: "playback")
            }
        }
    }

    // MARK: - Helpers

    private static func makeTickEffect() -> Effect<Action> {
        .run(id: "playback") { send in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(50))
                guard !Task.isCancelled else { break }
                await send(.playbackTick)
            }
        }
    }

    private static func clampOffset(_ offset: CGFloat, maxOffset: CGFloat) -> CGFloat {
        min(max(offset, 0), maxOffset)
    }

    private static func findMatchingKeyTimeIndex(in state: State) -> Int? {
        let tolerance = 2.0
        return state.config.keyTimePercentages.firstIndex {
            abs($0 - state.selectionStartPercentage) <= tolerance
        }
    }
}
