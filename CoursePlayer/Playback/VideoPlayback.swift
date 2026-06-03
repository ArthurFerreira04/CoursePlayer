import AVFoundation
import Foundation

struct PlaybackProgress: Equatable, Sendable {
    let currentTime: Double
    let duration: Double
}

protocol VideoPlayback: AnyObject {
    var player: AVPlayer? { get }
    var state: PlaybackState { get }
    var progress: PlaybackProgress { get }
    var onStateChange: ((PlaybackState) -> Void)? { get set }
    var onProgressChange: ((PlaybackProgress) -> Void)? { get set }

    func load(url: URL)
    func play()
    func pause()
    func togglePlayPause()
    func seekForward(seconds: Double)
    func seekBackward(seconds: Double)
    func seek(toProgress progress: Double)
    func replay()
    func teardown()
}
