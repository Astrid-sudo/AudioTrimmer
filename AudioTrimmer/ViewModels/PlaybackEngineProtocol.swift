import Foundation

protocol PlaybackEngineProtocol: AnyObject {
    var currentTime: TimeInterval { get set }
    var isPlaying: Bool { get set }
    func play(startTime: TimeInterval, endTime: TimeInterval)
    func pause()
    func reset(to time: TimeInterval)
    func togglePlayPause(startTime: TimeInterval, endTime: TimeInterval)
    func syncToSelection(startTime: TimeInterval)
}
