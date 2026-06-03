import Foundation

enum LessonLoaderError: LocalizedError, Equatable {
    case fileNotFound
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .fileNotFound: return "Arquivo de aulas não encontrado."
        case .decodingFailed: return "JSON de aulas inválido."
        }
    }
}

protocol LessonLoader: Sendable {
    func loadLessonDTOs() async throws -> [LessonDTO]
}

final class BundleLessonLoader: LessonLoader, Sendable {
    private let bundle: Bundle
    private let simulatedLatency: Duration

    init(bundle: Bundle = .main, simulatedLatency: Duration = .milliseconds(600)) {
        self.bundle = bundle
        self.simulatedLatency = simulatedLatency
    }

    func loadLessonDTOs() async throws -> [LessonDTO] {
        try await Task.sleep(for: simulatedLatency)

        guard let url = bundle.url(forResource: "lessons", withExtension: "json") else {
            throw LessonLoaderError.fileNotFound
        }

        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(LessonsResponseDTO.self, from: data).lessons
        } catch is DecodingError {
            throw LessonLoaderError.decodingFailed
        }
    }
}
