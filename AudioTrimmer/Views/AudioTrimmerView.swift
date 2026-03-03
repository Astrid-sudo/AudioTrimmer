import SwiftUI

struct AudioTrimmerView<Engine: PlaybackEngineProtocol>: View {
    @State private var store: Store<AudioTrimmerFeature.State, AudioTrimmerFeature.Action>

    init(config: AudioTrimmerConfig, engine: Engine) {
        let initialState = AudioTrimmerFeature.State(
            config: config,
            waveformLayout: WaveformLayout(
                containerWidth: 0,
                timelineLengthPercentage: config.timelineLengthPercentage,
                barWidth: Sizing.waveformBarWidth,
                barSpacing: Sizing.waveformBarSpacing
            )
        )
        _store = State(initialValue: Store(
            initialState: initialState,
            reducer: AudioTrimmerFeature.reducer(engine: engine)
        ))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.large) {
                keyTimeSection
                timelineSection
            }
            .padding(.horizontal, Spacing.medium)
            .padding(.top, Spacing.medium)
        }
        .onGeometryChange(for: CGFloat.self) { proxy in
            max(proxy.size.width - Spacing.medium * 4, 0)
        } action: { newWidth in
            store.send(.containerWidthChanged(newWidth))
        }
        .navigationTitle("Audio Trimmer")
        .onDisappear {
            store.send(.onDisappear)
        }
    }

    // MARK: - Sections

    private var keyTimeSection: some View {
        KeyTimeSelectionView(
            selectionStartPercentage: store.state.selectionStartPercentage,
            selectionEndPercentage: store.state.selectionEndPercentage,
            currentTimePercentage: store.state.currentTimePercentage,
            selectedKeyTimeIndex: store.state.selectedKeyTimeIndex,
            keyTimePercentages: store.state.config.keyTimePercentages,
            onSelectKeyTime: { index in
                store.send(.selectKeyTime(index))
            }
        )
    }

    private var timelineSection: some View {
        MusicTimelineView(
            selectionStartFormatted: store.state.selectionStartFormatted,
            selectionEndFormatted: store.state.selectionEndFormatted,
            currentTimeFormatted: store.state.currentTimeFormatted,
            isPlaying: store.state.isPlaying,
            onTogglePlayPause: { store.send(.togglePlayPause) },
            onReset: { store.send(.reset) }
        ) {
            waveformSection
        }
    }

    private var waveformSection: some View {
        WaveformView(
            state: store.state.waveformState,
            containerWidth: store.state.containerWidth,
            onDragChanged: { translation in
                store.send(.dragChanged(translation))
            },
            onDragEnded: {
                store.send(.dragEnded)
            }
        )
    }
}

#Preview {
    NavigationStack {
        AudioTrimmerView(
            config: AudioTrimmerConfig(
                trackLength: 120,
                keyTimePercentages: [10, 25, 40, 60, 80],
                timelineLengthPercentage: 10
            ),
            engine: MockPlaybackEngine()
        )
    }
}
