import Foundation

final class MockPlaybackEngine: PlaybackEngineProtocol {
    func play(startTime: TimeInterval, endTime: TimeInterval) {}
    func pause() {}
    func reset(to time: TimeInterval) {}
    func syncToSelection(startTime: TimeInterval) {}
}
