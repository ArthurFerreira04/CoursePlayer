import Testing
@testable import CoursePlayer

@MainActor
struct VideoPlayerViewModelTests {

    @Test func mirrorsPlaybackState() {
        let playback = MockVideoPlayback(
            state: .playing,
            progress: PlaybackProgress(currentTime: 30, duration: 120)
        )
        let viewModel = VideoPlayerViewModel(playback: playback)

        #expect(viewModel.state == .playing)
        #expect(viewModel.progressValue == 0.25)
    }

    @Test func seekForward() async {
        let playback = MockVideoPlayback(progress: PlaybackProgress(currentTime: 50, duration: 120))
        let viewModel = VideoPlayerViewModel(playback: playback)

        viewModel.seekForward()
        await Task.yield()

        #expect(viewModel.progress.currentTime == 60)
    }

    @Test func replay() async {
        let playback = MockVideoPlayback(state: .finished)
        let viewModel = VideoPlayerViewModel(playback: playback)

        viewModel.replay()
        await Task.yield()

        #expect(viewModel.state == .playing)
        #expect(viewModel.progress.currentTime == 0)
    }
}
