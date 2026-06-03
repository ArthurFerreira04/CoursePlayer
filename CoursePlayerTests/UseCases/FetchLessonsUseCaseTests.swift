import Testing
@testable import CoursePlayer

struct FetchLessonsUseCaseTests {

    @Test func returnsLessons() async throws {
        let expected = TestFixtures.lessons
        let useCase = FetchLessonsUseCase(repository: MockLessonRepository(lessons: expected))

        let lessons = try await useCase.execute()

        #expect(lessons == expected)
    }

    @Test func propagatesError() async {
        let useCase = FetchLessonsUseCase(
            repository: MockLessonRepository(behavior: .failure("Erro de rede"))
        )

        await #expect(throws: MockRepositoryError.self) {
            try await useCase.execute()
        }
    }
}
