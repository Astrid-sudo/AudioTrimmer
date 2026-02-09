import SwiftUI

struct KeyTimeSelectionView: View {
    let selectionStartPercentage: Double
    let selectionEndPercentage: Double
    let currentTimePercentage: Double
    let selectedKeyTimeIndex: Int?
    let keyTimePercentages: [Double]
    let onSelectKeyTime: (Int) -> Void

    var body: some View {
        VStack(spacing: Spacing.small) {
            Text("KeyTime Selection")
                .font(.headline)
                .foregroundStyle(.white)

            Text("Selection: \(selectionStartPercentage, specifier: "%.1f")% - \(selectionEndPercentage, specifier: "%.1f")%")
                .font(.subheadline)
                .foregroundStyle(.white)

            Text("Current: \(currentTimePercentage, specifier: "%.1f")%")
                .font(.subheadline)
                .foregroundStyle(Color.playbackCurrent)

            // KeyTime dots on track
            GeometryReader { geometry in
                let trackWidth = geometry.size.width
                ZStack(alignment: .leading) {
                    // Track line
                    RoundedRectangle(cornerRadius: CornerRadius.small)
                        .fill(Color.gray.opacity(0.4))
                        .frame(height: Sizing.trackHeight)

                    // Selection range indicator
                    let rangeWidth = trackWidth * CGFloat((selectionEndPercentage - selectionStartPercentage) / 100.0)
                    let rangeOffset = trackWidth * CGFloat(selectionStartPercentage / 100.0)
                    RoundedRectangle(cornerRadius: CornerRadius.small)
                        .fill(Color.selectionBorderStart)
                        .frame(width: rangeWidth, height: Sizing.trackHeight)
                        .offset(x: rangeOffset)

                    // Dots
                    ForEach(Array(keyTimePercentages.enumerated()), id: \.offset) { index, percentage in
                        let isSelected = selectedKeyTimeIndex == index
                        Circle()
                            .fill(isSelected ? Color.keyTimeSelected : Color.keyTimeDefault)
                            .frame(width: Sizing.keyTimeDot, height: Sizing.keyTimeDot)
                            .offset(x: trackWidth * CGFloat(percentage / 100.0) - Sizing.keyTimeDot / 2)
                            .onTapGesture {
                                onSelectKeyTime(index)
                            }
                    }
                }
                .frame(height: Sizing.keyTimeDot)
            }
            .frame(height: Sizing.keyTimeDot)
        }
        .padding()
        .background(Color.gray.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.extraLarge))
    }
}

#Preview {
    KeyTimeSelectionView(
        selectionStartPercentage: 25,
        selectionEndPercentage: 35,
        currentTimePercentage: 30,
        selectedKeyTimeIndex: 1,
        keyTimePercentages: [10, 25, 50, 75, 90],
        onSelectKeyTime: { _ in }
    )
    .preferredColorScheme(.dark)
}
