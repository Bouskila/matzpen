import SwiftUI

/// לוח המשחק. הלוח מרחבי, ולכן תמיד משמאל לימין גם בממשק עברי.
struct BoardView: View {
    let board: Board
    let arrowTurns: [Int]
    let hintedTile: Int?
    let onPress: (Int) -> Void

    private var spacing: CGFloat { board.size > 4 ? 6 : 10 }

    var body: some View {
        VStack(spacing: spacing) {
            ForEach(0..<board.size, id: \.self) { row in
                HStack(spacing: spacing) {
                    ForEach(0..<board.size, id: \.self) { column in
                        tileButton(row: row, column: column)
                    }
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .environment(\.layoutDirection, .leftToRight)
    }

    private func tileButton(row: Int, column: Int) -> some View {
        let index = row * board.size + column
        let tile = board.tiles[index]
        let isHinted = hintedTile == index

        return Button {
            onPress(index)
        } label: {
            TileView(tile: tile, arrowTurns: arrowTurns[index], isHinted: isHinted)
        }
        .buttonStyle(.plain)
        // האריח המוגדל נשאר מעל שכניו.
        .zIndex(isHinted ? 1 : 0)
        .accessibilityLabel(String(localized: "שורה \(row + 1), עמודה \(column + 1) משמאל") + (isHinted ? String(localized: ", מסומן ברמז") : ""))
        .accessibilityValue("טעינה \(tile.charge) מתוך 2, \(arrowDescription(at: index))")
        .accessibilityHint("מוסיף טעינה לאריח ולאריח שהחץ מצביע אליו, ומסובב את החץ")
    }

    private func arrowDescription(at index: Int) -> String {
        let direction: String
        switch board.tiles[index].arrow {
        case .up: direction = String(localized: "חץ למעלה")
        case .right: direction = String(localized: "חץ ימינה")
        case .down: direction = String(localized: "חץ למטה")
        case .left: direction = String(localized: "חץ שמאלה")
        }
        let outside = board.target(of: index) == nil ? String(localized: ", אל מחוץ ללוח") : ""
        return direction + outside
    }
}
