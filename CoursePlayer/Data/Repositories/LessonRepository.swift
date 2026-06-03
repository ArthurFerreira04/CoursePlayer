import Foundation

final class LessonRepository: LessonRepositoryProtocol, Sendable {
    private let loader: LessonLoader

    init(loader: LessonLoader) {
        self.loader = loader
    }

    func fetchLessons() async throws -> [Lesson] {
        try await loader.loadLessonDTOs().toDomain()
    }
}
