import SwiftUI

struct AudioTrimmerView<Engine: PlaybackEngineProtocol>: View {
    @State private var viewModel: AudioTrimmerViewModel<Engine>

    init(config: AudioTrimmerConfig, engine: Engine) {
        _viewModel = State(initialValue: AudioTrimmerViewModel(config: config, playback: engine))
    }

    var body: some View {
        GeometryReader { geometry in
            let containerWidth = max(geometry.size.width - Spacing.medium * 4, 0)

            ScrollView {
                VStack(spacing: Spacing.large) {
                    keyTimeSection(containerWidth: containerWidth)
                    timelineSection(containerWidth: containerWidth)
                }
                .padding(.horizontal, Spacing.medium)
                .padding(.top, Spacing.medium)
            }
            .onChange(of: containerWidth, initial: true) { _, newWidth in
                guard newWidth > 0 else { return }
                viewModel.updateContainerWidth(newWidth)
            }
        }
        .navigationTitle("Audio Trimmer")
    }

    // MARK: - Sections

    private func keyTimeSection(containerWidth: CGFloat) -> some View {
        KeyTimeSelectionView(
            selectionStartPercentage: viewModel.selectionStartPercentage,
            selectionEndPercentage: viewModel.selectionEndPercentage,
            currentTimePercentage: viewModel.currentTimePercentage,
            selectedKeyTimeIndex: viewModel.selectedKeyTimeIndex,
            keyTimePercentages: viewModel.config.keyTimePercentages,
            onSelectKeyTime: { index in
                viewModel.selectKeyTime(at: index, containerWidth: containerWidth)
            }
        )
    }

    private func timelineSection(containerWidth: CGFloat) -> some View {
        MusicTimelineView(
            selectionStartFormatted: viewModel.selectionStartFormatted,
            selectionEndFormatted: viewModel.selectionEndFormatted,
            currentTimeFormatted: viewModel.currentTimeFormatted,
            isPlaying: viewModel.isPlaying,
            onTogglePlayPause: { viewModel.togglePlayPause() },
            onReset: { viewModel.reset() }
        ) {
            waveformSection(containerWidth: containerWidth)
        }
    }

    private func waveformSection(containerWidth: CGFloat) -> some View {
        WaveformView(
            state: WaveformState(
                samples: viewModel.waveformSamples,
                barWidth: viewModel.barWidth,
                barSpacing: viewModel.barSpacing,
                totalWidth: viewModel.totalWaveformWidth,
                offset: viewModel.waveformOffset,
                selectionStartTime: viewModel.selectionStartTime,
                selectionEndTime: viewModel.selectionEndTime,
                currentTime: viewModel.currentTime,
                isOnKeyTime: viewModel.isOnKeyTime
            ),
            containerWidth: containerWidth,
            onDragChanged: { translation in
                viewModel.onDragChanged(translation: translation, containerWidth: containerWidth)
            },
            onDragEnded: {
                viewModel.onDragEnded(containerWidth: containerWidth)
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
