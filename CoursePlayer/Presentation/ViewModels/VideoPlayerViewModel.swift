import AVFoundation
import Observation

@Observable
@MainActor
final class VideoPlayerViewModel {
    private(set) var state: PlaybackState = .idle
    private(set) var progress = PlaybackProgress(currentTime: 0, duration: 0)

    private let playback: any VideoPlayback

    var player: AVPlayer? { playback.player }

    var progressValue: Double {
        guard progress.duration > 0 else { return 0 }
        return min(max(progress.currentTime / progress.duration, 0), 1)
    }

    var formattedCurrentTime: String { progress.currentTime.formattedClock }
    var formattedDuration: String { progress.duration.formattedClock }
    var isPlaying: Bool { state.isPlaying }

    init(playback: any VideoPlayback) {
        self.playback = playback
        wirePlaybackCallbacks()
    }

    func load(lesson: Lesson) {
        playback.load(url: lesson.videoURL)
    }

    func play() { playback.play() }
    func pause() { playback.pause() }
    func togglePlayPause() { playback.togglePlayPause() }
    func seekForward() { playback.seekForward(seconds: 10) }
    func seekBackward() { playback.seekBackward(seconds: 10) }
    func seek(to progress: Double) { playback.seek(toProgress: progress) }
    func replay() { playback.replay() }

    func onDisappear() {
        playback.teardown()
    }

    private func wirePlaybackCallbacks() {
        state = playback.state
        progress = playback.progress

        playback.onStateChange = { [weak self] newState in
            Task { @MainActor [weak self] in
                self?.state = newState
            }
        }

        playback.onProgressChange = { [weak self] newProgress in
            Task { @MainActor [weak self] in
                self?.progress = newProgress
            }
        }
    }
}
