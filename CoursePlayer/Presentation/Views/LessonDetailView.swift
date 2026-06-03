import SwiftUI

@MainActor
struct LessonDetailView: View {
    let lesson: Lesson
    @State private var playerViewModel: VideoPlayerViewModel

    init(lesson: Lesson, viewModel: VideoPlayerViewModel) {
        self.lesson = lesson
        _playerViewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VideoPlayerView(lesson: lesson, viewModel: playerViewModel)
        }
        .background(Theme.Color.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(lesson.title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
            }
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        LessonDetailView(
            lesson: MockData.sampleLesson,
            viewModel: VideoPlayerViewModel(
                playback: PreviewVideoPlayback(
                    state: .playing,
                    progress: PlaybackProgress(currentTime: 90, duration: 634)
                )
            )
        )
    }
}
#endif
