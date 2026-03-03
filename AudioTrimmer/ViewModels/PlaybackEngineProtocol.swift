import Foundation

protocol PlaybackEngineProtocol: AnyObject {
    func play(startTime: TimeInterval, endTime: TimeInterval)
    func pause()
    func reset(to time: TimeInterval)
    func syncToSelection(startTime: TimeInterval)
}
