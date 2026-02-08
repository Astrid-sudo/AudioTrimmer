import SwiftUI

struct WaveformView: View {
    let viewModel: AudioTrimmerViewModel
    let containerWidth: CGFloat

    private var windowWidth: CGFloat {
        viewModel.selectionWindowWidth(containerWidth: containerWidth)
    }

    private var windowStartX: CGFloat {
        (containerWidth - windowWidth) / 2
    }

    var body: some View {
        ZStack {
            // Scrollable waveform layer
            waveformBars
                .offset(x: -viewModel.waveformOffset + windowStartX)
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

            // Fixed selection window overlay
            selectionWindowOverlay
        }
        .frame(width: containerWidth, height: 80)
        .clipped()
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

    // MARK: - Selection Window Overlay

    private var selectionWindowOverlay: some View {
        HStack(spacing: 0) {
            // Left border with KeyTime dot icon
            VStack {
                Circle()
                    .fill(Color.selectionBorderStart)
                    .frame(width: 10, height: 10)
            }
            .frame(width: 4, height: 80)
            .background(Color.selectionBorderStart)

            Spacer()

            // Right border
            Rectangle()
                .fill(Color.selectionBorderEnd)
                .frame(width: 4, height: 80)
        }
        .frame(width: windowWidth)
        .position(x: containerWidth / 2, y: 40)
    }
}
