import SwiftUI

struct VideoPlayerView: View {
    let lesson: Lesson
    @State private var viewModel: VideoPlayerViewModel
    @State private var controlsVisible = true
    @State private var hideControlsTask: Task<Void, Never>?

    init(lesson: Lesson, viewModel: VideoPlayerViewModel) {
        self.lesson = lesson
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            videoSurface
            LessonInfoCard(lesson: lesson)
        }
        .background(Theme.Color.background)
        .onAppear {
            viewModel.load(lesson: lesson)
            controlsVisible = true
        }
        .onDisappear {
            hideControlsTask?.cancel()
            viewModel.onDisappear()
        }
        .onChange(of: viewModel.state) { _, state in
            onPlaybackStateChange(state)
        }
        .onChange(of: viewModel.isPlaying) { _, playing in
            if playing {
                scheduleHideControls()
            } else {
                hideControlsTask?.cancel()
                withAnimation(.easeInOut(duration: 0.2)) { controlsVisible = true }
            }
        }
    }

    private var videoSurface: some View {
        GeometryReader { proxy in
            let height = proxy.size.width * 9 / 16

            ZStack {
                Color.black

                if let player = viewModel.player, !viewModel.state.isFailed {
                    PlayerLayerView(player: player)
                }

                statusOverlay

                if showsTransportControls, controlsVisible {
                    VideoControlsView(viewModel: viewModel, onInteraction: scheduleHideControls)
                        .transition(.opacity)
                }
            }
            .frame(width: proxy.size.width, height: height)
            .clipped()
            .contentShape(Rectangle())
            .onTapGesture { toggleControls() }
            .accessibilityIdentifier("videoPlayer")
        }
        .aspectRatio(16 / 9, contentMode: .fit)
        .frame(maxWidth: .infinity)
    }

    private var showsTransportControls: Bool {
        viewModel.state.showsControls && !viewModel.state.isFinished
    }

    @ViewBuilder
    private var statusOverlay: some View {
        switch viewModel.state {
        case .loading:
            statusCard(title: "Carregando vídeo…", backdrop: true)
        case .buffering:
            statusCard(title: "Bufferizando…", backdrop: false)
        case .failed(let message):
            errorState(message: message)
        case .finished:
            finishedState
        default:
            EmptyView()
        }
    }

    private func toggleControls() {
        guard viewModel.state.showsControls || viewModel.state.isFinished else { return }

        withAnimation(.easeInOut(duration: 0.25)) {
            controlsVisible.toggle()
        }

        controlsVisible ? scheduleHideControls() : hideControlsTask?.cancel()
    }

    private func onPlaybackStateChange(_ state: PlaybackState) {
        switch state {
        case .playing:
            scheduleHideControls()
        case .loading, .failed, .paused, .finished:
            hideControlsTask?.cancel()
            controlsVisible = true
        default:
            break
        }
    }

    private func scheduleHideControls() {
        guard viewModel.isPlaying, showsTransportControls else { return }

        hideControlsTask?.cancel()
        hideControlsTask = Task {
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.25)) { controlsVisible = false }
            }
        }
    }

    private func statusCard(title: String, backdrop: Bool) -> some View {
        ZStack {
            if backdrop { Color.black.opacity(0.5) }
            VStack(spacing: 12) {
                ProgressView().controlSize(.large).tint(.white)
                Text(title).font(.subheadline.weight(.medium)).foregroundStyle(.white)
            }
            .padding(20)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
        }
        .allowsHitTesting(false)
    }

    private func errorState(message: String) -> some View {
        ZStack {
            Color.black.opacity(0.9)
            VStack(spacing: 14) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.largeTitle)
                    .foregroundStyle(Theme.Color.accent)
                Text("Não foi possível reproduzir")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(message)
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 24)
            }
        }
        .allowsHitTesting(false)
    }

    private var finishedState: some View {
        ZStack {
            Color.black.opacity(0.5)
            VStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.green)
                Text("Aula concluída")
                    .font(.headline)
                    .foregroundStyle(.white)

                Button {
                    viewModel.replay()
                    controlsVisible = true
                    scheduleHideControls()
                } label: {
                    Label("Assistir novamente", systemImage: "arrow.counterclockwise")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Theme.Color.accent, in: Capsule())
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
            }
            .padding(20)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
        }
    }
}

#if DEBUG
#Preview("Reproduzindo") {
    VideoPlayerView(
        lesson: MockData.sampleLesson,
        viewModel: VideoPlayerViewModel(
            playback: PreviewVideoPlayback(
                state: .playing,
                progress: PlaybackProgress(currentTime: 125, duration: 634)
            )
        )
    )
}

#Preview("Pausado") {
    VideoPlayerView(
        lesson: MockData.sampleLesson,
        viewModel: VideoPlayerViewModel(
            playback: PreviewVideoPlayback(
                state: .paused,
                progress: PlaybackProgress(currentTime: 42, duration: 634)
            )
        )
    )
}
#endif
