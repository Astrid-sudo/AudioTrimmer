import Foundation

@Observable
final class PlaybackEngine {
    var currentTime: TimeInterval = 0
    var isPlaying: Bool = false

    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private let tickInterval: TimeInterval = 0.05
    @ObservationIgnored private var selectionBounds: () -> (start: TimeInterval, end: TimeInterval)

    init(selectionBounds: @escaping () -> (start: TimeInterval, end: TimeInterval)) {
        self.selectionBounds = selectionBounds
    }

    func updateBounds(_ bounds: @escaping () -> (start: TimeInterval, end: TimeInterval)) {
        self.selectionBounds = bounds
    }

    func play() {
        guard !isPlaying else { return }
        isPlaying = true
        timer = Timer.scheduledTimer(withTimeInterval: tickInterval, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    func pause() {
        isPlaying = false
        timer?.invalidate()
        timer = nil
    }

    func reset() {
        pause()
        currentTime = selectionBounds().start
    }

    func togglePlayPause() {
        isPlaying ? pause() : play()
    }

    func syncToSelection() {
        currentTime = selectionBounds().start
    }

    private func tick() {
        let bounds = selectionBounds()
        currentTime += tickInterval
        if currentTime >= bounds.end {
            currentTime = bounds.start
        }
    }
}
