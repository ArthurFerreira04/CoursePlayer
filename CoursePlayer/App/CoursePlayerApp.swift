import SwiftUI

@main
struct CoursePlayerApp: App {
    @State private var dependencies = AppDependencies()

    var body: some Scene {
        WindowGroup {
            LessonListView(
                viewModel: dependencies.lessonListViewModel(),
                makeVideoPlayerViewModel: { dependencies.videoPlayerViewModel() }
            )
            .tint(Theme.Color.accent)
        }
    }
}
