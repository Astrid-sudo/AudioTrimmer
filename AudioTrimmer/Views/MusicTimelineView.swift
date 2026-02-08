import SwiftUI

struct MusicTimelineView: View {
    let viewModel: AudioTrimmerViewModel
    let containerWidth: CGFloat

    var body: some View {
        VStack(spacing: Spacing.small) {
            Text("Music Timeline")
                .font(.headline)
                .foregroundStyle(.white)

            Text("Selected: \(viewModel.selectionStartFormatted) → \(viewModel.selectionEndFormatted)")
                .font(.subheadline)
                .foregroundStyle(.white)

            Text("Current: \(viewModel.currentTimeFormatted)")
                .font(.subheadline)
                .foregroundStyle(Color.playbackCurrent)

            WaveformView(viewModel: viewModel, containerWidth: containerWidth)

            // Play / Reset buttons
            HStack(spacing: Spacing.medium) {
                ActionButton(
                    title: viewModel.isPlaying ? "Pause" : "Play",
                    color: .buttonPlay,
                    action: viewModel.togglePlayPause
                )

                ActionButton(
                    title: "Reset",
                    color: .buttonReset,
                    action: viewModel.reset
                )
            }
        }
        .padding()
        .background(Color.gray.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.extraLarge))
    }
}
