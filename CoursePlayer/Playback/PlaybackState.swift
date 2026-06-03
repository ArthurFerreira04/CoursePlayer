import Foundation

enum PlaybackState: Equatable, Sendable {
    case idle
    case loading
    case buffering
    case playing
    case paused
    case finished
    case failed(String)

    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }

    var isBuffering: Bool {
        if case .buffering = self { return true }
        return false
    }

    var isPlaying: Bool {
        if case .playing = self { return true }
        return false
    }

    var isFailed: Bool {
        if case .failed = self { return true }
        return false
    }

    var isFinished: Bool {
        if case .finished = self { return true }
        return false
    }

    var errorMessage: String? {
        if case .failed(let message) = self { return message }
        return nil
    }

    var showsControls: Bool {
        !isFailed && !isLoading
    }
}
