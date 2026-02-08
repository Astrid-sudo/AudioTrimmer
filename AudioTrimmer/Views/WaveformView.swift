import SwiftUI

struct WaveformView: View {
    let viewModel: AudioTrimmerViewModel
    let containerWidth: CGFloat

    private var windowWidth: CGFloat {
        containerWidth / 3
    }

    private var windowStartX: CGFloat {
        (containerWidth - windowWidth) / 2
    }

    /// Playback progress within selection (0.0 to 1.0)
    private var playbackProgress: CGFloat {
        let duration = viewModel.selectionEndTime - viewModel.selectionStartTime
        guard duration > 0 else { return 0 }
        let elapsed = viewModel.currentTime - viewModel.selectionStartTime
        return CGFloat(max(0, min(elapsed / duration, 1.0)))
    }

    var body: some View {
        ZStack {
            // Selection window background (behind everything)
            selectionWindowBackground

            // Scrollable waveform bars
            waveformBars
                .offset(x: (viewModel.totalWaveformWidth - windowWidth) / 2 - viewModel.waveformOffset)

            // Selection window border frame (on top)
            selectionWindowFrame
        }
        .frame(width: containerWidth, height: 80)
        .clipped()
        .contentShape(Rectangle())
        .gesture(
            DragGesture()
                .onChanged { value in
                    viewModel.onDragChanged(
                        translation: value.translation.width,
                        containerWidth: containerWidth
                    )
                }
                .onEnded { _ in
                    viewModel.onDragEnded(containerWidth: containerWidth)
                }
        )
    }

    // MARK: - Waveform Bars

    private var waveformBars: some View {
        HStack(alignment: .center, spacing: viewModel.barSpacing) {
            ForEach(Array(viewModel.waveformSamples.enumerated()), id: \.offset) { index, sample in
                let barX = CGFloat(index) * (viewModel.barWidth + viewModel.barSpacing)
                let isInsideWindow = barX >= viewModel.waveformOffset
                    && barX < viewModel.waveformOffset + windowWidth

                RoundedRectangle(cornerRadius: 1)
                    .fill(isInsideWindow ? Color.waveformActive : Color.waveformInactive)
                    .frame(width: viewModel.barWidth, height: 60 * sample)
            }
        }
    }

    // MARK: - Selection Window Background (with playback progress fill)

    private var selectionWindowBackground: some View {
        ZStack(alignment: .leading) {
            // Base background
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.white.opacity(0.05))

            // Playback progress fill (left to right)
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.playbackCurrent.opacity(0.25))
                .frame(width: windowWidth * playbackProgress)
        }
        .frame(width: windowWidth, height: 80)
    }

    // MARK: - Selection Window Frame (border + icons)

    private var selectionWindowFrame: some View {
        let isOnKeyTime = viewModel.isOnKeyTime
        return RoundedRectangle(cornerRadius: 4)
            .strokeBorder(isOnKeyTime ? Color.selectionBorderStart : Color.gray, lineWidth: 3)
            .frame(width: windowWidth, height: 80)
    }
}
