import SwiftUI

struct LessonCardView: View {
    let lesson: Lesson

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ZStack(alignment: .bottomTrailing) {
                LessonThumbnailView(lesson: lesson)

                HStack(spacing: Theme.Spacing.xs) {
                    if let number = lesson.lessonNumber {
                        Text("Aula \(number)")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.black.opacity(0.55), in: Capsule())
                    }

                    Label(lesson.formattedDuration, systemImage: "clock.fill")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.black.opacity(0.55), in: Capsule())
                }
                .padding(Theme.Spacing.sm)
            }
            .overlay {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 40))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, Theme.Color.accent.opacity(0.9))
            }

            Text(lesson.title)
                .font(.headline)
                .foregroundStyle(.primary)
                .lineLimit(2)

            Text(lesson.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Color.card, in: RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 10, y: 3)
        .accessibilityIdentifier("lessonCell")
    }
}

#if DEBUG
#Preview {
    LessonCardView(lesson: MockData.sampleLesson)
        .padding()
}
#endif
