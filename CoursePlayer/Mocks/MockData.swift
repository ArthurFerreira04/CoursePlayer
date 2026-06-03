#if DEBUG
import Foundation

enum MockData {
    static let lessons: [Lesson] = [
        lesson(
            id: "1",
            title: "Introdução ao AVFoundation",
            description: "AVPlayer, AVPlayerItem e streaming HLS.",
            duration: 634,
            seed: "preview-1"
        ),
        lesson(
            id: "2",
            title: "Como funciona o HLS",
            description: "Playlists .m3u8 e adaptive bitrate.",
            duration: 480,
            seed: "preview-2"
        )
    ]

    static let sampleLesson = lessons[0]

    static func lesson(
        id: String,
        title: String,
        description: String,
        duration: Int,
        seed: String
    ) -> Lesson {
        Lesson(
            id: id,
            title: title,
            description: description,
            duration: duration,
            videoURL: URL(string: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8")!,
            thumbnailURL: URL(string: "https://picsum.photos/seed/\(seed)/640/360")!
        )
    }
}
#endif
