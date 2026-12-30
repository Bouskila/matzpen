import SwiftUI

struct LevelCompleteView: View {
    let result: LevelResult
    let onNext: () -> Void
    let onReplay: () -> Void
    let onHome: () -> Void

    @State private var shownStars = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(result: LevelResult, onNext: @escaping () -> Void,
         onReplay: @escaping () -> Void, onHome: @escaping () -> Void) {
        self.result = result
        self.onNext = onNext
        self.onReplay = onReplay
        self.onHome = onHome
    }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                content
                    .padding(24)
                    .frame(maxWidth: 440)
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .accessibilityAddTraits(.isModal)
        .task(id: result) { await revealStars() }
    }

    private var content: some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Text(headline)
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .accessibilityAddTraits(.isHeader)
                Text("שלב \(result.levelNumber) · \(result.difficulty.title)")
                    .foregroundStyle(.secondary)
            }

            stars

            if result.isNewBest {
                Label("שיא חדש!", systemImage: "trophy.fill")
                    .font(.headline)
                    .foregroundStyle(.orange)
            }

            summary

            VStack(spacing: 12) {
                Button(action: onNext) {
                    Text("לשלב הבא")
                        .font(.title3.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                }
                .buttonStyle(.borderedProminent)

                HStack(spacing: 12) {
                    Button(action: onReplay) {
                        Label("שחק שוב", systemImage: "arrow.counterclockwise")
                            .frame(maxWidth: .infinity)
                    }
                    Button(action: onHome) {
                        Label("מסך הבית", systemImage: "house")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.bordered)
            }
            .buttonBorderShape(.roundedRectangle(radius: Theme.corner))
            .controlSize(.large)
            .tint(Theme.accent)
        }
    }

    private var stars: some View {
        HStack(spacing: 16) {
            ForEach(1...3, id: \.self) { index in
                let earned = index <= shownStars
                Image(systemName: earned ? "star.fill" : "star")
                    .font(.system(size: index == 2 ? 68 : 52))
                    .foregroundStyle(earned ? Color.yellow : Color.secondary.opacity(0.4))
                    .scaleEffect(earned || reduceMotion ? 1 : 0.7)
                    .rotationEffect(.degrees(earned || reduceMotion ? 0 : -30))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(result.stars) מתוך 3 כוכבים")
    }

    private var summary: some View {
        VStack(spacing: 12) {
            row("מהלכים", value: "\(result.movesUsed)")
            Divider()
            row("יעד", value: "\(result.par)")
            Divider()
            row("רמזים", value: "\(result.hintsUsed)")
            Divider()
            row("ניקוד", value: "\(result.score)")
        }
        .padding()
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.corner))
    }

    private func row(_ title: LocalizedStringKey, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }

    private var headline: LocalizedStringKey {
        switch result.stars {
        case 3: return "מושלם!"
        case 2: return "כל הכבוד!"
        default: return "השלב הושלם"
        }
    }

    private func revealStars() async {
        shownStars = 0
        guard result.stars > 0 else { return }
        for count in 1...min(result.stars, 3) {
            try? await Task.sleep(for: .milliseconds(300))
            if Task.isCancelled { return }
            withAnimation(reduceMotion ? nil : .spring(response: 0.4, dampingFraction: 0.5)) {
                shownStars = count
            }
        }
    }
}
