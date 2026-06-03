import Foundation

extension Int {
    var formattedClock: String {
        Double(self).formattedClock
    }
}

extension Double {
    var formattedClock: String {
        guard isFinite, self >= 0 else { return "00:00" }

        let total = Int(rounded(.down))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
