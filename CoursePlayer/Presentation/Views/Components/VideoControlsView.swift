import SwiftUI

struct VideoControlsView: View {
    let viewModel: VideoPlayerViewModel
    let onInteraction: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.black.opacity(0.4), .clear, .clear, .black.opacity(0.8)],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer(minLength: 0)
                transportControls.padding(.bottom, Theme.Spacing.xs)
                progressRow
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.bottom, Theme.Spacing.md)
            }
        }
    }

    private var transportControls: some View {
        HStack(spacing: 32) {
            skipButton(
                "gobackward.10",
                label: "Voltar 10 segundos",
                accessibilityIdentifier: "seekBackwardButton"
            ) {
                viewModel.seekBackward()
                onInteraction()
            }

            Button {
                viewModel.togglePlayPause()
                onInteraction()
            } label: {
                Image(systemName: viewModel.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(Theme.Color.accent)
                    .frame(width: 68, height: 68)
                    .background(.white, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(viewModel.isPlaying ? "Pausar" : "Reproduzir")
            .accessibilityIdentifier(viewModel.isPlaying ? "pauseButton" : "playButton")

            skipButton(
                "goforward.10",
                label: "Avançar 10 segundos",
                accessibilityIdentifier: "seekForwardButton"
            ) {
                viewModel.seekForward()
                onInteraction()
            }
        }
    }

    private var progressRow: some View {
        VStack(spacing: Theme.Spacing.xs) {
            VideoProgressBar(progress: viewModel.progressValue) { value in
                viewModel.seek(to: value)
                onInteraction()
            }

            HStack {
                Text(viewModel.formattedCurrentTime)
                Spacer()
                Text(viewModel.formattedDuration)
            }
            .font(.caption.weight(.semibold).monospacedDigit())
            .foregroundStyle(.white.opacity(0.95))
        }
    }

    private func skipButton(
        _ icon: String,
        label: String,
        accessibilityIdentifier: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 46, height: 46)
                .background(.white.opacity(0.16), in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityIdentifier(accessibilityIdentifier)
    }
}
