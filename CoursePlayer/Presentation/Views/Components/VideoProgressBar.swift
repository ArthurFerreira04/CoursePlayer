import SwiftUI

struct VideoProgressBar: View {
    let progress: Double
    let onSeek: (Double) -> Void

    var body: some View {
        GeometryReader { geometry in
            let width = max(geometry.size.width, 1)
            let fill = width * min(max(progress, 0), 1)

            ZStack(alignment: .leading) {
                Capsule().fill(.white.opacity(0.28)).frame(height: 5)
                Capsule()
                    .fill(LinearGradient(colors: [Theme.Color.accent, Theme.Color.accentAlt], startPoint: .leading, endPoint: .trailing))
                    .frame(width: fill, height: 5)
                Circle()
                    .fill(.white)
                    .frame(width: 14, height: 14)
                    .shadow(color: .black.opacity(0.3), radius: 2, y: 1)
                    .offset(x: max(fill - 7, 0))
            }
            .frame(height: 14)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { onSeek(min(max($0.location.x / width, 0), 1)) }
            )
        }
        .frame(height: 14)
    }
}
