import SwiftUI

struct AudioTrimmerView: View {
    @State private var viewModel: AudioTrimmerViewModel

    init(config: AudioTrimmerConfig) {
        _viewModel = State(initialValue: AudioTrimmerViewModel(config: config))
    }

    var body: some View {
        GeometryReader { geometry in
            let containerWidth = max(geometry.size.width - Spacing.medium * 4, 0)

            ScrollView {
                VStack(spacing: Spacing.large) {
                    KeyTimeSelectionView(
                        viewModel: viewModel,
                        containerWidth: containerWidth
                    )

                    MusicTimelineView(
                        viewModel: viewModel,
                        containerWidth: containerWidth
                    )
                }
                .padding(.horizontal, Spacing.medium)
                .padding(.top, Spacing.medium)
            }
        }
        .navigationTitle("Audio Trimmer")
    }
}

#Preview {
    NavigationStack {
        AudioTrimmerView(config: AudioTrimmerConfig(
            trackLength: 120,
            keyTimePercentages: [10, 25, 40, 60, 80],
            timelineLengthPercentage: 10
        ))
    }
}
