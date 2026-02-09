import Foundation

struct WaveformState {
    let samples: [CGFloat]
    let barWidth: CGFloat
    let barSpacing: CGFloat
    let totalWidth: CGFloat
    let offset: CGFloat
    let selectionStartTime: TimeInterval
    let selectionEndTime: TimeInterval
    let currentTime: TimeInterval
    let isOnKeyTime: Bool
}
