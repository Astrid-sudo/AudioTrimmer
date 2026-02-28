import SwiftUI

struct MusicTimelineView<WaveformContent: View>: View {
    let selectionStartFormatted: String
    let selectionEndFormatted: String
    let currentTimeFormatted: String
    let isPlaying: Bool
    let onTogglePlayPause: () -> Void
    let onReset: () -> Void
    @ViewBuilder let waveform: WaveformContent

    var body: some View {
        VStack(spacing: Spacing.small) {
            Text("Music Timeline")
                .font(.headline)
                .foregroundStyle(Color.textPrimary)

            Text("Selected: \(selectionStartFormatted) → \(selectionEndFormatted)")
                .font(.subheadline)
                .foregroundStyle(Color.textPrimary)

            Text("Current: \(currentTimeFormatted)")
                .font(.subheadline)
                .foregroundStyle(Color.playbackCurrent)

            waveform

            // Play / Reset buttons
            HStack(spacing: Spacing.medium) {
                ActionButton(
                    title: isPlaying ? "Pause" : "Play",
                    color: .buttonPlay,
                    action: onTogglePlayPause
                )

                ActionButton(
                    title: "Reset",
                    color: .buttonReset,
                    action: onReset
                )
            }
        }
        .padding()
        .background(Color.gray.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.extraLarge))
    }
}

#Preview {
    MusicTimelineView(
        selectionStartFormatted: "0:00",
        selectionEndFormatted: "0:12",
        currentTimeFormatted: "0:05",
        isPlaying: false,
        onTogglePlayPause: {},
        onReset: {}
    ) {
        // Placeholder waveform for preview
        RoundedRectangle(cornerRadius: CornerRadius.medium)
            .fill(Color.gray.opacity(0.3))
            .frame(height: Sizing.waveformHeight)
    }
    .preferredColorScheme(.dark)
}
