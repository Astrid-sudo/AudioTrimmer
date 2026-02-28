import Foundation

struct WaveformLayout {
    let containerWidth: CGFloat
    let samples: [CGFloat]
    let barWidth: CGFloat
    let barSpacing: CGFloat

    init(containerWidth: CGFloat, timelineLengthPercentage: Double,
         barWidth: CGFloat, barSpacing: CGFloat) {
        self.containerWidth = containerWidth
        self.barWidth = barWidth
        self.barSpacing = barSpacing
        guard containerWidth > 0, timelineLengthPercentage > 0 else {
            self.samples = []
            return
        }
        let windowWidth = containerWidth * Sizing.selectionWindowRatio
        let totalW = windowWidth * 100.0 / CGFloat(timelineLengthPercentage)
        let count = max(Int(ceil(totalW / (barWidth + barSpacing))), 1)
        self.samples = (0..<count).map { _ in CGFloat.random(in: 0.1...1.0) }
    }

    var totalWidth: CGFloat {
        CGFloat(samples.count) * (barWidth + barSpacing)
    }

    var selectionWindowWidth: CGFloat {
        containerWidth * Sizing.selectionWindowRatio
    }

    var maxOffset: CGFloat {
        max(totalWidth - selectionWindowWidth, 0)
    }
}
