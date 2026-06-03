#if DEBUG
import AVFoundation
import Foundation

final class PreviewLessonRepository: LessonRepositoryProtocol, @unchecked Sendable {
    private let lessons: [Lesson]

    init(lessons: [Lesson] = MockData.lessons) {
        self.lessons = lessons
    }

    func fetchLessons() async throws -> [Lesson] {
        try await Task.sleep(for: .milliseconds(200))
        return lessons
    }
}

final class PreviewVideoPlayback: VideoPlayback {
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

    func load(url: URL) {}
    func play() { state = .playing }
    func pause() { state = .paused }
    func togglePlayPause() { state = state.isPlaying ? .paused : .playing }
    func seekForward(seconds: Double = 10) {}
    func seekBackward(seconds: Double = 10) {}
    func seek(toProgress value: Double) {}
    func replay() { state = .playing }
    func teardown() {}
}
#endif
