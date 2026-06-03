import Foundation

struct LessonDTO: Decodable, Sendable {
    let id: String
    let title: String
    let description: String
    let duration: Int
    let videoUrl: String
    let thumbnailUrl: String?
}

struct LessonsResponseDTO: Decodable, Sendable {
    let lessons: [LessonDTO]
}
