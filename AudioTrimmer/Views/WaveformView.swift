import SwiftUI

struct WaveformView: View {
    let state: WaveformState
    let containerWidth: CGFloat
    let onDragChanged: (CGFloat) -> Void
    let onDragEnded: () -> Void

    private var windowWidth: CGFloat {
        containerWidth * Sizing.selectionWindowRatio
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

        return Canvas { context, size in
            let centerY = size.height / 2

            for (index, sample) in state.samples.enumerated() {
                let barX = CGFloat(index) * (state.barWidth + state.barSpacing)
                let barHeight = Sizing.waveformBarMaxHeight * sample
                let barY = centerY - barHeight / 2
                let rect = CGRect(x: barX, y: barY, width: state.barWidth, height: barHeight)
                let path = Path(roundedRect: rect, cornerRadius: CornerRadius.minimal)

                let isInsideWindow = barX >= state.offset
                    && (barX + state.barWidth) < state.offset + windowWidth

                context.fill(path, with: .color(isInsideWindow ? Color.waveformActive : Color.waveformInactive))

                if isInsideWindow {
                    let playedWidth = min(max(playheadX - barX, 0), state.barWidth)
                    if playedWidth > 0 {
                        let playedRect = CGRect(x: barX, y: barY, width: playedWidth, height: barHeight)
                        context.fill(Path(roundedRect: playedRect, cornerRadius: CornerRadius.minimal),
                                     with: .color(Color.waveformPlayed))
                    }
                }
            }
        }
        .frame(width: state.totalWidth, height: Sizing.waveformHeight)
    }

    // MARK: - Selection Window Background (with playback progress fill)

    private var selectionWindowBackground: some View {
        ZStack(alignment: .leading) {
            // Base background
            Color.selectionWindowBackground

            // Playback progress fill (left to right)
            Color.playbackCurrent
                .frame(width: windowWidth * playbackProgress)
        }
        .frame(width: windowWidth, height: Sizing.waveformHeight)
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.medium))
    }

    // MARK: - Selection Window Frame (border + icons)

    private var selectionWindowFrame: some View {
        RoundedRectangle(cornerRadius: CornerRadius.medium)
            .strokeBorder(state.isOnKeyTime ? Color.selectionBorderStart : Color.gray, lineWidth: Sizing.selectionWindowBorderWidth)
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
