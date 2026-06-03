import Testing
@testable import CoursePlayer

@MainActor
struct LessonListViewModelTests {

    @Test func success() async {
        let viewModel = LessonListViewModel(
            fetchLessons: FetchLessonsUseCase(repository: MockLessonRepository(lessons: TestFixtures.lessons))
        )

        await viewModel.loadLessons()

        guard case .loaded(let lessons) = viewModel.state else {
            Issue.record("Estado inesperado: \(viewModel.state)")
            return
        }
        #expect(lessons.count == TestFixtures.lessons.count)
    }

    @Test func failure() async {
        let viewModel = LessonListViewModel(
            fetchLessons: FetchLessonsUseCase(
                repository: MockLessonRepository(behavior: .failure("Falha simulada"))
            )
        )

        await viewModel.loadLessons()

        guard case .failed(let message) = viewModel.state else {
            Issue.record("Estado inesperado: \(viewModel.state)")
            return
        }
        #expect(message == "Falha simulada")
    }
}
