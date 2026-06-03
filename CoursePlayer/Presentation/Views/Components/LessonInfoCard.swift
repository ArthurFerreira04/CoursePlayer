import SwiftUI

struct LessonInfoCard: View {
    let lesson: Lesson

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            if let number = lesson.lessonNumber {
                Text("Aula \(number)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.Color.accent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Theme.Color.accent.opacity(0.12), in: Capsule())
            }

            Text(lesson.title)
                .font(.title3.weight(.semibold))

            Label(lesson.formattedDuration, systemImage: "clock.fill")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Theme.Color.accent)

            Text(lesson.description)
                .font(.body)
                .foregroundStyle(.secondary)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.lg)
        .background(Theme.Color.card, in: RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.lg)
    }
}
