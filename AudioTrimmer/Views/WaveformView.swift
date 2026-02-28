import SwiftUI

struct WaveformView: View {
    let state: WaveformState
    let containerWidth: CGFloat
    let onDragChanged: (CGFloat) -> Void
    let onDragEnded: () -> Void

    private var windowWidth: CGFloat {
        containerWidth / 3
    }

    private var windowStartX: CGFloat {
        (containerWidth - windowWidth) / 2
    }

    /// Playback progress within selection (0.0 to 1.0)
    private var playbackProgress: CGFloat {
        let duration = state.selectionEndTime - state.selectionStartTime
        guard duration > 0 else { return 0 }
        let elapsed = state.currentTime - state.selectionStartTime
        return CGFloat(max(0, min(elapsed / duration, 1.0)))
    }

    var body: some View {
        ZStack {
            // Inner clipped layer: background + bars stay inside the frame
            ZStack {
                selectionWindowBackground

                waveformBars
                    .offset(x: (state.totalWidth - windowWidth) / 2 - state.offset)
            }
            .frame(width: containerWidth, height: Sizing.waveformHeight)
            .clipped()

            // Frame lives outside clipped layer so scale animation isn't cut off
            selectionWindowFrame
        }
        .frame(width: containerWidth, height: Sizing.waveformHeight)
        .contentShape(Rectangle())
        .gesture(
            DragGesture()
                .onChanged { value in
                    onDragChanged(value.translation.width)
                }
                .onEnded { _ in
                    onDragEnded()
                }
        )
    }

    // MARK: - Waveform Bars

    private var waveformBars: some View {
        let playheadX = state.offset + windowWidth * playbackProgress

        return HStack(alignment: .center, spacing: state.barSpacing) {
            ForEach(Array(state.samples.enumerated()), id: \.offset) { index, sample in
                let barX = CGFloat(index) * (state.barWidth + state.barSpacing)
                let isInsideWindow = barX >= state.offset
                    && (barX + state.barWidth) < state.offset + windowWidth
                let playedWidth = isInsideWindow
                    ? min(max(playheadX - barX, 0), state.barWidth)
                    : 0

                RoundedRectangle(cornerRadius: CornerRadius.minimal)
                    .fill(isInsideWindow ? Color.waveformActive : Color.waveformInactive)
                    .frame(width: state.barWidth, height: Sizing.waveformBarMaxHeight * sample)
                    .overlay(alignment: .leading) {
                        Rectangle()
                            .fill(Color.waveformPlayed)
                            .frame(width: playedWidth)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.minimal))
            }
        }
    }

    // MARK: - Selection Window Background (with playback progress fill)

    private var selectionWindowBackground: some View {
        ZStack(alignment: .leading) {
            // Base background
            RoundedRectangle(cornerRadius: CornerRadius.medium)
                .fill(Color.white.opacity(0.05))

            // Playback progress fill (left to right)
            RoundedRectangle(cornerRadius: CornerRadius.medium)
                .fill(Color.playbackCurrent.opacity(1))
                .frame(width: windowWidth * playbackProgress)
        }
        .frame(width: windowWidth, height: Sizing.waveformHeight)
    }

    // MARK: - Selection Window Frame (border + icons)

    private var selectionWindowFrame: some View {
        RoundedRectangle(cornerRadius: CornerRadius.medium)
            .strokeBorder(state.isOnKeyTime ? Color.selectionBorderStart : Color.gray, lineWidth: Sizing.selectionWindowBorder)
            .frame(width: windowWidth, height: Sizing.waveformHeight)
            .scaleEffect(state.isOnKeyTime ? 1.02 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.65), value: state.isOnKeyTime)
    }
}

#Preview {
    WaveformView(
        state: WaveformState(
            samples: (0..<300).map { _ in CGFloat.random(in: 0.1...1.0) },
            barWidth: Sizing.waveformBarWidth,
            barSpacing: Sizing.waveformBarSpacing,
            totalWidth: 300 * (Sizing.waveformBarWidth + Sizing.waveformBarSpacing),
            offset: 0,
            selectionStartTime: 0,
            selectionEndTime: 12,
            currentTime: 5,
            isOnKeyTime: false
        ),
        containerWidth: 350,
        onDragChanged: { _ in },
        onDragEnded: {}
    )
    .preferredColorScheme(.dark)
}
