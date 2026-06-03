import AVFoundation
@testable import CoursePlayer

final class MockVideoPlayback: VideoPlayback {
    var player: AVPlayer? { nil }

    private(set) var state: PlaybackState {
        didSet { onStateChange?(state) }
    }

    private(set) var progress: PlaybackProgress {
        didSet { onProgressChange?(progress) }
    }

    var onStateChange: ((PlaybackState) -> Void)?
    var onProgressChange: ((PlaybackProgress) -> Void)?

    init(
        state: PlaybackState = .playing,
        progress: PlaybackProgress = PlaybackProgress(currentTime: 125, duration: 634)
    ) {
        self.state = state
        self.progress = progress
    }

    func load(url: URL) {
        state = .playing
        progress = PlaybackProgress(currentTime: 0, duration: 634)
    }

    func play() { state = .playing }
    func pause() { state = .paused }
    func togglePlayPause() { state = state.isPlaying ? .paused : .playing }

    func seekForward(seconds: Double = 10) {
        let target = min(progress.currentTime + seconds, progress.duration)
        progress = PlaybackProgress(currentTime: target, duration: progress.duration)
    }

    func seekBackward(seconds: Double = 10) {
        let target = max(progress.currentTime - seconds, 0)
        progress = PlaybackProgress(currentTime: target, duration: progress.duration)
    }

    func seek(toProgress value: Double) {
        let target = progress.duration * min(max(value, 0), 1)
        progress = PlaybackProgress(currentTime: target, duration: progress.duration)
    }

    func replay() {
        progress = PlaybackProgress(currentTime: 0, duration: progress.duration)
        state = .playing
    }

    func teardown() {
        state = .idle
        progress = PlaybackProgress(currentTime: 0, duration: 0)
        onStateChange = nil
        onProgressChange = nil
    }
}
