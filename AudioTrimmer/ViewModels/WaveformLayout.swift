import Foundation

struct WaveformLayout {
    let samples: [CGFloat]
    let barWidth: CGFloat = Sizing.waveformBarWidth
    let barSpacing: CGFloat = Sizing.waveformBarSpacing

    var totalWidth: CGFloat {
        CGFloat(samples.count) * (barWidth + barSpacing)
    }

    func selectionWindowWidth(containerWidth: CGFloat) -> CGFloat {
        containerWidth / 3
    }

    func maxOffset(containerWidth: CGFloat) -> CGFloat {
        let windowWidth = selectionWindowWidth(containerWidth: containerWidth)
        return max(totalWidth - windowWidth, 0)
    }
}
