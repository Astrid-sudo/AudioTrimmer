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
                Button {
                    viewModel.togglePlayPause()
                } label: {
                    Text(viewModel.isPlaying ? "Pause" : "Play")
                        .fontWeight(.semibold)
                        .frame(width: Sizing.buttonWidth, height: Sizing.buttonHeight)
                        .background(Color.buttonPlay)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.large))
                }

                Button {
                    viewModel.reset()
                } label: {
                    Text("Reset")
                        .fontWeight(.semibold)
                        .frame(width: Sizing.buttonWidth, height: Sizing.buttonHeight)
                        .background(Color.buttonReset)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.large))
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.extraLarge))
    }
}
