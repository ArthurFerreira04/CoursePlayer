import Foundation
import Testing
@testable import CoursePlayer

struct LessonMapperTests {

    @Test func mapsDTO() throws {
        let dto = LessonDTO(
            id: "1",
            title: "Aula teste",
            description: "Descrição",
            duration: 120,
            videoUrl: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8",
            thumbnailUrl: "https://picsum.photos/seed/test/640/360"
        )

        let lesson = try dto.toDomain()

        #expect(lesson.id == "1")
        #expect(lesson.videoURL.absoluteString.contains(".m3u8"))
    }

    @Test func fallbackThumbnail() throws {
        let dto = LessonDTO(
            id: "9",
            title: "Sem thumb",
            description: "Desc",
            duration: 60,
            videoUrl: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8",
            thumbnailUrl: nil
        )

        let lesson = try dto.toDomain()
        #expect(lesson.thumbnailURL.absoluteString.contains("courseplayer-9"))
    }

    @Test func invalidVideoURL() {
        let dto = LessonDTO(
            id: "2",
            title: "Inválida",
            description: "Desc",
            duration: 60,
            videoUrl: "",
            thumbnailUrl: nil
        )

        #expect(throws: LessonMappingError.self) {
            try dto.toDomain()
        }
    }
}
