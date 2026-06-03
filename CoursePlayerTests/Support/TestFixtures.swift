import Foundation
@testable import CoursePlayer

enum TestFixtures {
    static let lessons: [Lesson] = [
        Lesson(
            id: "1",
            title: "Introdução ao AVFoundation",
            description: "AVPlayer e HLS.",
            duration: 634,
            videoURL: URL(string: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8")!,
            thumbnailURL: URL(string: "https://picsum.photos/seed/test-1/640/360")!
        )
    ]
}
