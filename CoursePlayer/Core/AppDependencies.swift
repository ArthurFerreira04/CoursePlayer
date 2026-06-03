import Foundation

@MainActor
final class AppDependencies {
    private let fetchLessons: FetchLessonsUseCase

    init(
        loader: (any LessonLoader)? = nil,
        repository: (any LessonRepositoryProtocol)? = nil
    ) {
        let resolvedLoader = loader ?? BundleLessonLoader()
        let resolvedRepository = repository ?? LessonRepository(loader: resolvedLoader)
        fetchLessons = FetchLessonsUseCase(repository: resolvedRepository)
    }

    func lessonListViewModel() -> LessonListViewModel {
        LessonListViewModel(fetchLessons: fetchLessons)
    }

    func videoPlayerViewModel(playback: (any VideoPlayback)? = nil) -> VideoPlayerViewModel {
        VideoPlayerViewModel(playback: playback ?? AVLessonPlayer())
    }
}
