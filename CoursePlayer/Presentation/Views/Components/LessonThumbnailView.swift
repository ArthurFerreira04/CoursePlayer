import SwiftUI

struct LessonThumbnailView: View {
    let lesson: Lesson
    var cornerRadius: CGFloat = Theme.Radius.md

    var body: some View {
        ZStack {
            AsyncImage(url: lesson.thumbnailURL) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                default:
                    LinearGradient(
                        colors: [Theme.Color.accent, Theme.Color.accentAlt],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
            }

            LinearGradient(
                colors: [.clear, .black.opacity(0.55)],
                startPoint: .center,
                endPoint: .bottom
            )
        }
        .aspectRatio(16 / 9, contentMode: .fill)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}
