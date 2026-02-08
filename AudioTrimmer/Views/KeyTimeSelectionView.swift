import SwiftUI

struct KeyTimeSelectionView: View {
    let viewModel: AudioTrimmerViewModel
    let containerWidth: CGFloat

    var body: some View {
        VStack(spacing: 8) {
            Text("KeyTime Selection")
                .font(.headline)
                .foregroundStyle(.white)

            Text("Selection: \(viewModel.selectionStartPercentage, specifier: "%.1f")% - \(viewModel.selectionEndPercentage, specifier: "%.1f")%")
                .font(.subheadline)
                .foregroundStyle(.white)

            Text("Current: \(viewModel.currentTimePercentage, specifier: "%.1f")%")
                .font(.subheadline)
                .foregroundStyle(Color.playbackCurrent)

            // KeyTime dots on track
            GeometryReader { geometry in
                let trackWidth = geometry.size.width
                ZStack(alignment: .leading) {
                    // Track line
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.gray.opacity(0.4))
                        .frame(height: 4)

                    // Selection range indicator
                    let rangeWidth = trackWidth * CGFloat((viewModel.selectionEndPercentage - viewModel.selectionStartPercentage) / 100.0)
                    let rangeOffset = trackWidth * CGFloat(viewModel.selectionStartPercentage / 100.0)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.selectionBorderStart)
                        .frame(width: rangeWidth, height: 4)
                        .offset(x: rangeOffset)

                    // Dots
                    ForEach(Array(viewModel.config.keyTimePercentages.enumerated()), id: \.offset) { index, percentage in
                        let isSelected = viewModel.selectedKeyTimeIndex == index
                        Circle()
                            .fill(isSelected ? Color.keyTimeSelected : Color.keyTimeDefault)
                            .frame(width: 20, height: 20)
                            .offset(x: trackWidth * CGFloat(percentage / 100.0) - 10)
                            .onTapGesture {
                                viewModel.selectKeyTime(at: index, containerWidth: containerWidth)
                            }
                    }
                }
                .frame(height: 20)
            }
            .frame(height: 20)
        }
        .padding()
        .background(Color.gray.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
