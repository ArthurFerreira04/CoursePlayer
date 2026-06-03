import SwiftUI

struct LessonListView: View {
    @State private var viewModel: LessonListViewModel
    private let makeVideoPlayerViewModel: () -> VideoPlayerViewModel

    init(
        viewModel: LessonListViewModel,
        makeVideoPlayerViewModel: @escaping @MainActor () -> VideoPlayerViewModel
    ) {
        _viewModel = State(initialValue: viewModel)
        self.makeVideoPlayerViewModel = makeVideoPlayerViewModel
    }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                let padding = Theme.horizontalPadding(width: proxy.size.width)

                Group {
                    switch viewModel.state {
                    case .idle, .loading:
                        ProgressView("Carregando aulas…")
                            .tint(Theme.Color.accent)
                    case .loaded:
                        lessonList(padding: padding)
                    case .failed(let message):
                        ContentUnavailableView {
                            Label("Erro ao carregar", systemImage: "wifi.exclamationmark")
                        } description: {
                            Text(message)
                        } actions: {
                            Button("Tentar novamente") {
                                Task { await viewModel.loadLessons() }
                            }
                            .tint(Theme.Color.accent)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .background(Theme.Color.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("CoursePlayer")
                        .font(.headline.weight(.semibold))
                }
            }
            .task { await viewModel.loadLessons() }
            .navigationDestination(for: Lesson.self) { lesson in
                LessonDetailView(lesson: lesson, viewModel: makeVideoPlayerViewModel())
            }
        }
    }

    private func lessonList(padding: CGFloat) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                header
                    .padding(.horizontal, padding)

                LazyVStack(spacing: Theme.Spacing.md) {
                    ForEach(viewModel.lessons) { lesson in
                        NavigationLink(value: lesson) {
                            LessonCardView(lesson: lesson)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, padding)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .padding(.top, Theme.Spacing.sm)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Curso iOS")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.9))

            Text("Vídeo com AVPlayer e HLS")
                .font(.title.bold())
                .foregroundStyle(.white)

            Text("\(viewModel.lessons.count) aulas")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.xl)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .fill(LinearGradient(colors: [Theme.Color.heroTop, Theme.Color.heroBottom], startPoint: .topLeading, endPoint: .bottomTrailing))
        }
    }
}

#if DEBUG
#Preview {
    LessonListView(
        viewModel: LessonListViewModel(
            fetchLessons: FetchLessonsUseCase(repository: PreviewLessonRepository())
        ),
        makeVideoPlayerViewModel: {
            VideoPlayerViewModel(playback: PreviewVideoPlayback(state: .playing))
        }
    )
}
#endif
