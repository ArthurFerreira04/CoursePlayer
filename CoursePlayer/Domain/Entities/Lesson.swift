import Foundation

struct Lesson: Identifiable, Hashable, Sendable, Equatable {
    let id: String
    let title: String
    let description: String
    let duration: Int
    let videoURL: URL
    let thumbnailURL: URL

    var formattedDuration: String {
        duration.formattedClock
    }

    var lessonNumber: Int? {
        Int(id)
    }
}
