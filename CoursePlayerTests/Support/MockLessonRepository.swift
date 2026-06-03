import Foundation
@testable import CoursePlayer

final class MockLessonRepository: LessonRepositoryProtocol, @unchecked Sendable {
    enum Behavior: Sendable {
        case success([Lesson])
        case failure(String)
    }

    private let behavior: Behavior

    init(behavior: Behavior) {
        self.behavior = behavior
    }

    init(lessons: [Lesson] = TestFixtures.lessons) {
        self.behavior = .success(lessons)
    }

    func fetchLessons() async throws -> [Lesson] {
        switch behavior {
        case .success(let lessons):
            return lessons
        case .failure(let message):
            throw MockRepositoryError.message(message)
        }
    }
}

enum MockRepositoryError: LocalizedError, Equatable {
    case message(String)

    var errorDescription: String? {
        switch self {
        case .message(let text): return text
        }
    }
}
