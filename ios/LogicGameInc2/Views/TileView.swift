import SwiftUI

/// אריח בודד: חץ, ונקודות שמציגות את הטעינה גם ללא צבע.
struct TileView: View {
    let tile: Tile
    /// זווית מצטברת ברבעי סיבוב עם כיוון השעון; 0 = למעלה.
    let arrowTurns: Int
    let isHinted: Bool

    private var foreground: Color { tile.charge == 0 ? .primary : .black }

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ZStack {
                RoundedRectangle(cornerRadius: Theme.corner)
                    .fill(Theme.tile(charge: tile.charge))
                RoundedRectangle(cornerRadius: Theme.corner)
                    .strokeBorder(isHinted ? Theme.accent : Color.primary.opacity(0.12),
                                  lineWidth: isHinted ? 5 : 1)
                VStack(spacing: side * 0.08) {
                    Image(systemName: "arrow.up")
                        .font(.system(size: side * 0.38, weight: .bold))
                        .rotationEffect(.degrees(Double(arrowTurns) * 90))
                    HStack(spacing: side * 0.08) {
                        ForEach(0..<2, id: \.self) { dot in
                            Image(systemName: dot < tile.charge ? "circle.fill" : "circle")
                                .font(.system(size: side * 0.13, weight: .bold))
                                .opacity(dot < tile.charge ? 1 : 0.35)
                        }
                    }
                }
                .foregroundStyle(foreground)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
        .scaleEffect(isHinted ? 1.05 : 1)
    }
}
