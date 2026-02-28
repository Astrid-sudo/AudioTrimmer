import Foundation

@Observable
final class MockPlaybackEngine: PlaybackEngineProtocol {
    var currentTime: TimeInterval = 0
    var isPlaying: Bool = false

    @ObservationIgnored private var playbackTask: Task<Void, Never>?
    @ObservationIgnored private let tickInterval: TimeInterval = 0.05

    deinit {
        playbackTask?.cancel()
    }

    func play(startTime: TimeInterval, endTime: TimeInterval) {
        guard !isPlaying else { return }
        isPlaying = true
        playbackTask = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(50))
                guard let self, !Task.isCancelled else { break }
                self.tick(startTime: startTime, endTime: endTime)
            }
        }
    }

    func pause() {
        isPlaying = false
        playbackTask?.cancel()
        playbackTask = nil
    }

    func reset(to time: TimeInterval) {
        pause()
        currentTime = time
    }

    func togglePlayPause(startTime: TimeInterval, endTime: TimeInterval) {
        isPlaying ? pause() : play(startTime: startTime, endTime: endTime)
    }

    func syncToSelection(startTime: TimeInterval) {
        currentTime = startTime
    }

    private func tick(startTime: TimeInterval, endTime: TimeInterval) {
        currentTime += tickInterval
        if currentTime >= endTime {
            currentTime = startTime
        }
    }
}
