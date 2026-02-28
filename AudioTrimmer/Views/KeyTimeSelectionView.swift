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
                .foregroundStyle(Color.textPrimary)

            Text("Selection: \(selectionStartPercentage, specifier: "%.1f")% - \(selectionEndPercentage, specifier: "%.1f")%")
                .font(.subheadline)
                .foregroundStyle(Color.textPrimary)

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
                        .animation(.spring(response: 0.2, dampingFraction: 0.9), value: selectionStartPercentage)

                    // Dots
                    ForEach(Array(keyTimePercentages.enumerated()), id: \.offset) { index, percentage in
                        let isSelected = selectedKeyTimeIndex == index
                        Circle()
                            .fill(isSelected ? Color.keyTimeSelected : Color.keyTimeDefault)
                            .frame(width: Sizing.keyTimeDot, height: Sizing.keyTimeDot)
                            .scaleEffect(isSelected ? 1.3 : 1.0)
                            .animation(.spring(response: 0.3, dampingFraction: 0.65), value: isSelected)
                            .frame(width: Sizing.keyTimeDotTapTarget, height: Sizing.keyTimeDotTapTarget)
                            .contentShape(Circle())
                            .offset(x: trackWidth * CGFloat(percentage / 100.0) - Sizing.keyTimeDotTapTarget / 2)
                            .onTapGesture {
                                onSelectKeyTime(index)
                            }
                    }
                }
                .frame(height: Sizing.keyTimeDotTapTarget)
            }
            .frame(height: Sizing.keyTimeDotTapTarget)
        }
        .padding()
        .background(Color.gray.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.extraLarge))
        .onChange(of: selectedKeyTimeIndex) { old, new in
            guard new != nil && old != new else { return }
            let rigid = UIImpactFeedbackGenerator(style: .rigid)
            let light = UIImpactFeedbackGenerator(style: .light)
            rigid.prepare()
            light.prepare()
            rigid.impactOccurred()
            Task {
                try? await Task.sleep(for: .milliseconds(100))
                light.impactOccurred()
            }
        }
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
