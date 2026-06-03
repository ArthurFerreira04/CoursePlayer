import Testing
@testable import CoursePlayer

struct PlaybackStateTests {

    @Test func flags() {
        #expect(PlaybackState.loading.isLoading)
        #expect(PlaybackState.buffering.isBuffering)
        #expect(PlaybackState.playing.isPlaying)
        #expect(PlaybackState.failed("x").isFailed)
        #expect(!PlaybackState.failed("x").showsControls)
    }
}
