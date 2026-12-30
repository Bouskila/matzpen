import SwiftUI

struct RulesView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    rule("לחיצה מוסיפה טעינה לאריח ולשכן שהחץ מצביע אליו.",
                         description: "לפני הלחיצה ואחריה") {
                        pair((0, .right), (1, .right))
                        step
                        pair((1, .down), (2, .right))
                    }

                    rule("אחרי כל לחיצה החץ מסתובב 90° עם כיוון השעון.",
                         description: "חץ למעלה, אחר כך ימינה, אחר כך למטה") {
                        ExampleTile(charge: 0, arrow: .up)
                        step
                        ExampleTile(charge: 0, arrow: .right)
                        step
                        ExampleTile(charge: 0, arrow: .down)
                    }

                    rule("הטעינה עולה 0, 1, 2 וחוזרת ל-0. כבו את כל האריחים לפני שנגמרים המהלכים.",
                         description: "אריח כבוי, טעינה 1, טעינה 2, ושוב כבוי") {
                        ExampleTile(charge: 0, arrow: nil)
                        step
                        ExampleTile(charge: 1, arrow: nil)
                        step
                        ExampleTile(charge: 2, arrow: nil)
                        step
                        ExampleTile(charge: 0, arrow: nil)
                    }

                    Text("3 כוכבים: פתרון בתוך היעד. שימוש ברמז מגביל ל-2 כוכבים.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("איך משחקים?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("הבנתי") { dismiss() }
                }
            }
        }
        .tint(Theme.accent)
        .presentationDetents([.medium, .large])
    }

    /// שלב הבא בדוגמה. כיוון החץ מתאים לכיוון הקריאה.
    private var step: some View {
        Image(systemName: "arrow.forward")
            .font(.caption)
            .foregroundStyle(.secondary)
    }

    /// שני אריחים סמוכים. כמו בלוח עצמו, הפריסה תמיד משמאל לימין.
    private func pair(_ left: (Int, Direction), _ right: (Int, Direction)) -> some View {
        HStack(spacing: 4) {
            ExampleTile(charge: left.0, arrow: left.1)
            ExampleTile(charge: right.0, arrow: right.1)
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private func rule<Example: View>(_ text: LocalizedStringKey, description: LocalizedStringKey,
                                     @ViewBuilder example: () -> Example) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) { example() }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(description)
            Text(text)
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.corner))
    }
}

private struct ExampleTile: View {
    let charge: Int
    let arrow: Direction?

    var body: some View {
        VStack(spacing: 2) {
            if let arrow {
                // שמות סמלים מוחלטים (left/right) אינם מתהפכים ב-RTL.
                Image(systemName: symbol(for: arrow))
                    .font(.headline)
            }
            Text(verbatim: "\(charge)")
                .font(arrow == nil ? .headline : .caption2)
        }
        .foregroundStyle(charge == 0 ? Color.primary : Color.white)
        .frame(width: 44, height: 44)
        .background(Theme.tile(charge: charge), in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Color.secondary.opacity(0.3)))
    }

    private func symbol(for direction: Direction) -> String {
        switch direction {
        case .up: return "arrow.up"
        case .right: return "arrow.right"
        case .down: return "arrow.down"
        case .left: return "arrow.left"
        }
    }
}
