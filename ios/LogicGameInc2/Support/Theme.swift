import SwiftUI

enum Theme {
    static let background = Color(uiColor: .systemGroupedBackground)
    static let surface = Color(uiColor: .secondarySystemGroupedBackground)
    static let accent = Color.indigo
    static let corner: CGFloat = 14

    /// צבע לפי טעינה: 0 כבוי, 1, 2.
    static func tile(charge: Int) -> Color {
        switch charge {
        case 1: return .orange
        case 2: return .pink
        default: return surface
        }
    }
}

extension Difficulty {
    var title: String {
        switch self {
        case .easy: return String(localized: "קל")
        case .medium: return String(localized: "בינוני")
        case .hard: return String(localized: "קשה")
        }
    }
}
