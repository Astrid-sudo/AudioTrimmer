import SwiftUI

struct MusicTimelineView: View {
    let viewModel: AudioTrimmerViewModel
    let containerWidth: CGFloat

    var body: some View {
        VStack(spacing: 8) {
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
            HStack(spacing: 16) {
                Button {
                    viewModel.togglePlayPause()
                } label: {
                    Text(viewModel.isPlaying ? "Pause" : "Play")
                        .fontWeight(.semibold)
                        .frame(width: 80, height: 40)
                        .background(Color.buttonPlay)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                Button {
                    viewModel.reset()
                } label: {
                    Text("Reset")
                        .fontWeight(.semibold)
                        .frame(width: 80, height: 40)
                        .background(Color.buttonReset)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
