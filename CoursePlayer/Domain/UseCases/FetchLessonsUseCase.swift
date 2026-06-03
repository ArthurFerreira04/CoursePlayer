import Foundation

struct FetchLessonsUseCase: Sendable {
    private let repository: LessonRepositoryProtocol

    init(repository: LessonRepositoryProtocol) {
        self.repository = repository
    }

    func execute() async throws -> [Lesson] {
        try await repository.fetchLessons()
    }
}
