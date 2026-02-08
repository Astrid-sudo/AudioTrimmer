import Foundation

struct AudioTrimmerConfig: Hashable {
    let trackLength: TimeInterval
    let keyTimePercentages: [Double]
    let timelineLengthPercentage: Double
}
