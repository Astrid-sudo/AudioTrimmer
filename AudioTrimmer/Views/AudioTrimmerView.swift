import SwiftUI

struct AudioTrimmerView<Engine: PlaybackEngineProtocol>: View {
    @State private var viewModel: AudioTrimmerViewModel<Engine>

    init(config: AudioTrimmerConfig, engine: Engine) {
        _viewModel = State(initialValue: AudioTrimmerViewModel(config: config, playback: engine))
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
            viewModel.updateContainerWidth(newWidth)
        }
        .navigationTitle("Audio Trimmer")
        .onDisappear {
            viewModel.reset()
        }
    }

    // MARK: - Sections

    private var keyTimeSection: some View {
        KeyTimeSelectionView(
            selectionStartPercentage: viewModel.selectionStartPercentage,
            selectionEndPercentage: viewModel.selectionEndPercentage,
            currentTimePercentage: viewModel.currentTimePercentage,
            selectedKeyTimeIndex: viewModel.selectedKeyTimeIndex,
            keyTimePercentages: viewModel.config.keyTimePercentages,
            onSelectKeyTime: { index in
                viewModel.selectKeyTime(at: index)
            }
        )
    }

    private var timelineSection: some View {
        MusicTimelineView(
            selectionStartFormatted: viewModel.selectionStartFormatted,
            selectionEndFormatted: viewModel.selectionEndFormatted,
            currentTimeFormatted: viewModel.currentTimeFormatted,
            isPlaying: viewModel.isPlaying,
            onTogglePlayPause: { viewModel.togglePlayPause() },
            onReset: { viewModel.reset() }
        ) {
            waveformSection
        }
    }

    private var waveformSection: some View {
        WaveformView(
            state: viewModel.waveformState,
            containerWidth: viewModel.containerWidth,
            onDragChanged: { translation in
                viewModel.onDragChanged(translation: translation)
            },
            onDragEnded: {
                viewModel.onDragEnded()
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
