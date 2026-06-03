import Foundation
import Observation

@Observable
@MainActor
final class LessonListViewModel {
    private(set) var state: LoadState<[Lesson]> = .idle

    private let fetchLessons: FetchLessonsUseCase

    var lessons: [Lesson] {
        if case .loaded(let items) = state { return items }
        return []
    }

    init(fetchLessons: FetchLessonsUseCase) {
        self.fetchLessons = fetchLessons
    }

    func loadLessons() async {
        guard state != .loading else { return }
        state = .loading

        do {
            let items = try await fetchLessons.execute()
            state = .loaded(items)
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
