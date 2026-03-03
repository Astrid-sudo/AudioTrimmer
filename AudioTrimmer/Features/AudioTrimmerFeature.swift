import Foundation

// MARK: - AudioTrimmerFeature
//
// The complete TCA Feature for the audio trimmer screen.
// Contains State, Action, and reducer.
//
// Before vs. after the refactor:
//   Before: isPlaying and currentTime lived inside MockPlaybackEngine (@Observable class)
//           wasPlayingBeforeDrag was hidden in the ViewModel (@ObservationIgnored)
//           the tick loop was buried inside Engine.play()
//
//   After:  all state is consolidated in one State struct (readable at a glance)
//           the tick loop is an explicit named Effect managed by the Store

enum AudioTrimmerFeature {

    // MARK: - State
    //
    // A snapshot of everything the trimmer screen needs at a given moment.
    // Data only — no behaviour. All UI reads exclusively from here.
    //
    // Reading this struct tells you everything the screen "remembers":
    //   - user configuration (config)
    //   - waveform layout (waveformLayout)
    //   - drag state (waveformOffset, dragStartOffset)
    //   - playback state (currentTime, isPlaying)
    //   - interaction helper (wasPlayingBeforeDrag — should playback resume after drag?)
    struct State {
        let config: AudioTrimmerConfig
        var waveformLayout: WaveformLayout

        // Current horizontal scroll position of the waveform in points. 0 = leftmost.
        var waveformOffset: CGFloat = 0

        // The offset at the moment a drag gesture began.
        // Used as the baseline when computing the new offset during drag.
        var dragStartOffset: CGFloat = 0

        // Index of the currently snapped KeyTime point (nil = none selected).
        var selectedKeyTimeIndex: Int?

        // Whether playback was active when the drag gesture started.
        // Dragging pauses playback; dragEnded uses this flag to decide whether to resume.
        // Before: hidden with @ObservationIgnored, invisible to the outside world.
        // After:  part of State — fully transparent.
        var wasPlayingBeforeDrag: Bool = false

        // Current playback position in seconds.
        // Before: lived in MockPlaybackEngine, only readable through the Engine.
        // After:  lives here; the .playbackTick Reducer case increments it every 50ms.
        var currentTime: TimeInterval = 0

        // Whether playback is currently active.
        // Before: lived in MockPlaybackEngine.
        // After:  lives here.
        var isPlaying: Bool = false

        // MARK: - Computed: Percentages
        //
        // These convert the raw pixel offset into percentages and times.
        // They store nothing — every read recomputes from waveformOffset on the fly.

        // waveformOffset as a percentage of totalWidth (0–100).
        var selectionStartPercentage: Double {
            guard waveformLayout.totalWidth > 0 else { return 0 }
            return (Double(waveformOffset) / Double(waveformLayout.totalWidth)) * 100.0
        }

        // End of the selection window = start + configured length, capped at 100%.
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

        // Packages the relevant State fields into the value type WaveformView expects.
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

    // MARK: - Action
    //
    // The complete inventory of events that can occur on this screen.
    // Reading this enum gives an instant overview of every possible interaction.
    //
    // Notice .playbackTick:
    //   This Action is NOT triggered by the user. It is sent automatically by the
    //   tick Effect every 50ms. The View never calls store.send(.playbackTick) directly.
    //   Its existence ensures that even currentTime updates flow through the Reducer,
    //   keeping state mutation at a single entry point.
    enum Action {
        case containerWidthChanged(CGFloat)  // view size changed (onGeometryChange)
        case dragChanged(CGFloat)            // user is dragging the waveform
        case dragEnded                       // user released the waveform
        case selectKeyTime(Int)             // user tapped a KeyTime dot
        case togglePlayPause                 // user tapped the play/pause button
        case reset                           // user tapped the reset button
        case playbackTick                    // fired every 50ms by the tick Effect to advance currentTime
        case onDisappear                     // view disappeared — clean up
    }

    // MARK: - Reducer
    //
    // engine: the audio engine abstracted behind a Protocol.
    //   Currently MockPlaybackEngine (no-op). Swap in AVPlaybackEngine for real audio.
    //
    // The Reducer captures `engine` and calls its synchronous methods (play/pause/reset)
    // directly inside the switch — those calls complete instantly, so no Effect is needed.
    static func reducer<Engine: PlaybackEngineProtocol>(
        engine: Engine
    ) -> (inout State, Action) -> Effect<Action> {

        return { state, action in
            switch action {

            // Recalculate waveform layout when the view's width changes
            // (first layout pass, or device rotation).
            // Preserves selectionStartPercentage so the selection stays at the same
            // relative position within the new layout.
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
                return .none  // pure layout math, no async work

            // While the user drags:
            //   1. If playing, pause and record that we were playing before drag
            //   2. Compute new waveformOffset from drag translation
            //   3. Check whether the new position snaps to a KeyTime
            //   4. Sync currentTime so the playhead follows the selection
            //
            // Returns .cancel(id: "playback"):
            //   Cancels the tick loop regardless of whether it was running.
            //   If no Task is registered under "playback", .cancel is a safe no-op.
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

            // When the user lifts their finger:
            //   Lock in dragStartOffset for the next drag gesture.
            //   If playback was active before the drag, resume it and restart the tick loop.
            //
            // makeTickEffect() returns .run(id: "playback").
            // The Store cancels any existing "playback" Task before launching the new one,
            // so there is never more than one tick Task running simultaneously.
            case .dragEnded:
                state.dragStartOffset = state.waveformOffset
                if state.wasPlayingBeforeDrag {
                    state.wasPlayingBeforeDrag = false
                    state.isPlaying = true
                    engine.play(startTime: state.selectionStartTime, endTime: state.selectionEndTime)
                    return makeTickEffect()
                }
                return .none

            // Jump to the selected KeyTime position.
            // If playing: pause → move → resume (replacing the tick Task via the same id).
            // If not playing: just move.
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
                    return makeTickEffect()  // .run(id: "playback") — auto-replaces the old Task
                }
                return .none

            // Toggle between playing and paused.
            //
            // Playing → Paused:
            //   Update isPlaying synchronously, call engine.pause(),
            //   return .cancel(id: "playback") so the Store stops the tick Task.
            //
            // Paused → Playing:
            //   Update isPlaying synchronously, call engine.play(),
            //   return .run(id: "playback") so the Store starts a tick Task.
            //
            // Key point: the Reducer does not launch the Task itself.
            // It only *describes* the intent; the Store *executes* it.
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

            // Sent automatically by the tick Effect every 50ms — never called by the UI.
            // Advances currentTime by one tick interval; loops back to start if past the end.
            //
            // This case is the clearest illustration of the TCA closed loop:
            //   Effect (async) → send(.playbackTick) → Reducer (sync) → re-render
            case .playbackTick:
                state.currentTime += 0.05
                if state.currentTime >= state.selectionEndTime {
                    state.currentTime = state.selectionStartTime
                }
                return .none  // the tick Effect's loop continues on its own

            // Stop playback and cancel the tick Task when the view disappears.
            case .onDisappear:
                state.isPlaying = false
                state.currentTime = state.selectionStartTime
                engine.reset(to: state.selectionStartTime)
                return .cancel(id: "playback")
            }
        }
    }

    // MARK: - Private Helpers

    // Builds the Effect that drives the playback tick loop.
    //
    // Returns .run(id: "playback") — a *description* of the work to be done.
    // Nothing is executed here; the Store launches the actual Task in handle().
    //
    // The shared id "playback" guarantees at most one tick Task runs at any time.
    // Sending .run with the same id automatically cancels the previous Task.
    private static func makeTickEffect() -> Effect<Action> {
        .run(id: "playback") { send in
            // This closure is what the Store places inside a Task.
            // `send` is the callback provided by the Store; calling it is equivalent
            // to calling store.send(...) from outside.
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(50))
                guard !Task.isCancelled else { break }
                // Every 50ms: send .playbackTick → Reducer increments currentTime → UI re-renders
                await send(.playbackTick)
            }
            // The loop exits when the Task is cancelled (e.g. user pauses or drags).
            // No extra cleanup needed — the Store already nilled out tasks["playback"].
        }
    }

    // Clamps offset to the valid scroll range [0, maxOffset].
    private static func clampOffset(_ offset: CGFloat, maxOffset: CGFloat) -> CGFloat {
        min(max(offset, 0), maxOffset)
    }

    // Returns the index of the KeyTime whose percentage is within 2% of the current selection start.
    private static func findMatchingKeyTimeIndex(in state: State) -> Int? {
        let tolerance = 2.0
        return state.config.keyTimePercentages.firstIndex {
            abs($0 - state.selectionStartPercentage) <= tolerance
        }
    }
}
