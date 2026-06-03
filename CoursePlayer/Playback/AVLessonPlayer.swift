import AVFoundation

final class AVLessonPlayer: VideoPlayback {
    private(set) var player: AVPlayer?
    private(set) var state: PlaybackState = .idle {
        didSet {
            guard oldValue != state else { return }
            onStateChange?(state)
        }
    }
    private(set) var progress = PlaybackProgress(currentTime: 0, duration: 0) {
        didSet {
            guard oldValue != progress else { return }
            onProgressChange?(progress)
        }
    }

    var onStateChange: ((PlaybackState) -> Void)?
    var onProgressChange: ((PlaybackProgress) -> Void)?

    private var timeObserver: Any?
    private var statusObservation: NSKeyValueObservation?
    private var timeControlObservation: NSKeyValueObservation?
    private var endObserver: NSObjectProtocol?
    private var isItemReady = false

    deinit {
        removeObservers()
        player?.pause()
        player = nil
    }

    func load(url: URL) {
        teardownObserversAndPlayer()

        progress = PlaybackProgress(currentTime: 0, duration: 0)
        state = .loading

        let item = AVPlayerItem(url: url)
        let avPlayer = AVPlayer(playerItem: item)
        player = avPlayer

        observeItemStatus(item)
        observeTimeControlStatus(avPlayer)
        observePeriodicTime(avPlayer)
        observePlaybackEnded(item)
    }

    func play() {
        player?.play()
    }

    func pause() {
        player?.pause()
    }

    func togglePlayPause() {
        guard let player else { return }
        player.timeControlStatus == .playing ? pause() : play()
    }

    func seekForward(seconds: Double = 10) {
        seek(by: seconds)
    }

    func seekBackward(seconds: Double = 10) {
        seek(by: -seconds)
    }

    func seek(toProgress value: Double) {
        guard progress.duration > 0 else { return }
        let target = progress.duration * min(max(value, 0), 1)
        seek(toSeconds: target)
    }

    func replay() {
        seek(toSeconds: 0)
        play()
    }

    func teardown() {
        teardownObserversAndPlayer()
        onStateChange = nil
        onProgressChange = nil
        isItemReady = false
        state = .idle
        progress = PlaybackProgress(currentTime: 0, duration: 0)
    }

    private func teardownObserversAndPlayer() {
        removeObservers()
        player?.pause()
        player = nil
    }

    private func observeItemStatus(_ item: AVPlayerItem) {
        statusObservation = item.observe(\.status, options: [.new, .initial]) { [weak self] item, _ in
            let status = item.status
            let error = item.error?.localizedDescription
            let duration = item.duration.seconds

            DispatchQueue.main.async {
                self?.handleItemStatus(status, errorDescription: error, durationSeconds: duration)
            }
        }
    }

    private func observeTimeControlStatus(_ player: AVPlayer) {
        timeControlObservation = player.observe(\.timeControlStatus, options: [.new, .initial]) { [weak self] player, _ in
            let status = player.timeControlStatus
            DispatchQueue.main.async {
                self?.handleTimeControlStatus(status)
            }
        }
    }

    private func observePeriodicTime(_ player: AVPlayer) {
        let interval = CMTime(seconds: 0.25, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self else { return }

            let current = time.seconds
            let duration = player.currentItem?.duration.seconds
            self.applyPeriodicUpdate(currentSeconds: current, itemDuration: duration)
        }
    }

    private func observePlaybackEnded(_ item: AVPlayerItem) {
        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            self?.state = .finished
        }
    }

    private func handleItemStatus(
        _ status: AVPlayerItem.Status,
        errorDescription: String?,
        durationSeconds: Double
    ) {
        switch status {
        case .unknown:
            isItemReady = false
            state = .loading

        case .readyToPlay:
            isItemReady = true
            if durationSeconds.isFinite, durationSeconds > 0 {
                progress = PlaybackProgress(currentTime: progress.currentTime, duration: durationSeconds)
            }
            if case .failed = state { return }
            syncPlaybackStateFromPlayer()

        case .failed:
            isItemReady = false
            state = .failed(errorDescription ?? "Falha ao carregar o vídeo.")

        @unknown default:
            break
        }
    }

    private func handleTimeControlStatus(_ status: AVPlayer.TimeControlStatus) {
        guard isItemReady, !state.isFailed, !state.isFinished else { return }
        syncPlaybackStateFromPlayer(explicit: status)
    }

    private func syncPlaybackStateFromPlayer(explicit: AVPlayer.TimeControlStatus? = nil) {
        guard let player else { return }

        switch explicit ?? player.timeControlStatus {
        case .waitingToPlayAtSpecifiedRate:
            state = .buffering
        case .playing:
            state = .playing
        case .paused:
            state = .paused
        @unknown default:
            break
        }
    }

    private func applyPeriodicUpdate(currentSeconds: Double, itemDuration: Double?) {
        var updated = progress
        if currentSeconds.isFinite {
            updated = PlaybackProgress(currentTime: currentSeconds, duration: updated.duration)
        }
        if let itemDuration, itemDuration.isFinite, itemDuration > 0 {
            updated = PlaybackProgress(currentTime: updated.currentTime, duration: itemDuration)
        }
        progress = updated
    }

    private func seek(by offset: Double) {
        let target = max(0, min(progress.currentTime + offset, progress.duration))
        seek(toSeconds: target)
    }

    private func seek(toSeconds seconds: Double) {
        guard let player else { return }
        let time = CMTime(seconds: seconds, preferredTimescale: 600)
        player.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero)
        progress = PlaybackProgress(currentTime: seconds, duration: progress.duration)
    }

    private func removeObservers() {
        if let timeObserver, let player {
            player.removeTimeObserver(timeObserver)
        }
        timeObserver = nil
        statusObservation?.invalidate()
        statusObservation = nil
        timeControlObservation?.invalidate()
        timeControlObservation = nil
        if let endObserver {
            NotificationCenter.default.removeObserver(endObserver)
            self.endObserver = nil
        }
    }
}
