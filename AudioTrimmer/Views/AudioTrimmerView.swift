import SwiftUI

struct AudioTrimmerView: View {
    @State private var viewModel: AudioTrimmerViewModel

    init(config: AudioTrimmerConfig) {
        _viewModel = State(initialValue: AudioTrimmerViewModel(config: config))
    }

    var body: some View {
        GeometryReader { geometry in
            let containerWidth = geometry.size.width - 64 // outer padding (16×2) + inner padding (16×2)

            ScrollView {
                VStack(spacing: 24) {
                    KeyTimeSelectionView(
                        viewModel: viewModel,
                        containerWidth: containerWidth
                    )

                    MusicTimelineView(
                        viewModel: viewModel,
                        containerWidth: containerWidth
                    )
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
            }
        }
        .navigationTitle("Audio Trimmer")
        .preferredColorScheme(.dark)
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
