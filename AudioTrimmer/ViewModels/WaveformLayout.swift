import Foundation

struct WaveformLayout {
    let containerWidth: CGFloat
    let samples: [CGFloat]
    let barWidth: CGFloat = Sizing.waveformBarWidth
    let barSpacing: CGFloat = Sizing.waveformBarSpacing

    init(containerWidth: CGFloat, timelineLengthPercentage: Double) {
        self.containerWidth = containerWidth
        guard containerWidth > 0, timelineLengthPercentage > 0 else {
            self.samples = []
            return
        }
        let windowWidth = containerWidth / 3
        let totalW = windowWidth * 100.0 / CGFloat(timelineLengthPercentage)
        let count = max(Int(ceil(totalW / (Sizing.waveformBarWidth + Sizing.waveformBarSpacing))), 1)
        self.samples = (0..<count).map { _ in CGFloat.random(in: 0.1...1.0) }
    }

    var totalWidth: CGFloat {
        CGFloat(samples.count) * (barWidth + barSpacing)
    }

    var selectionWindowWidth: CGFloat {
        containerWidth / 3
    }

    var maxOffset: CGFloat {
        max(totalWidth - selectionWindowWidth, 0)
    }
}
