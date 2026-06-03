import Foundation

enum LessonMappingError: LocalizedError, Equatable {
    case invalidVideoURL(String)

    var errorDescription: String? {
        switch self {
        case .invalidVideoURL(let url):
            return "URL de vídeo inválida: \(url)"
        }
    }
}

extension LessonDTO {
    func toDomain() throws -> Lesson {
        guard let videoURL = URL(string: videoUrl) else {
            throw LessonMappingError.invalidVideoURL(videoUrl)
        }

        let thumbnailURL = thumbnailUrl.flatMap(URL.init(string:))
            ?? Self.fallbackThumbnailURL(id: id)

        return Lesson(
            id: id,
            title: title,
            description: description,
            duration: duration,
            videoURL: videoURL,
            thumbnailURL: thumbnailURL
        )
    }

    private static func fallbackThumbnailURL(id: String) -> URL {
        URL(string: "https://picsum.photos/seed/courseplayer-\(id)/640/360")!
    }
}

extension Array where Element == LessonDTO {
    func toDomain() throws -> [Lesson] {
        try map { try $0.toDomain() }
    }
}
