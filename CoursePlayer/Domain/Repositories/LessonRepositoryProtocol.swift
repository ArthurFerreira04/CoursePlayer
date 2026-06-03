import Foundation

protocol LessonRepositoryProtocol: Sendable {
    func fetchLessons() async throws -> [Lesson]
}
