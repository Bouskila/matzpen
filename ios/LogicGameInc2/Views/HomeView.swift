import SwiftUI

struct HomeView: View {
    let store: ProgressStore
    @Binding var difficulty: Difficulty
    let onPlay: () -> Void

    @State private var showsRules = false

    // אתחול מפורש: בלעדיו ה-@State הפרטי הופך את האתחול האוטומטי לפרטי.
    init(store: ProgressStore, difficulty: Binding<Difficulty>, onPlay: @escaping () -> Void) {
        self.store = store
        self._difficulty = difficulty
        self.onPlay = onPlay
    }

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Text(verbatim: "logic game inc2")
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            Picker("רמת קושי", selection: $difficulty) {
                ForEach(Difficulty.allCases) { level in
                    Text(level.title).tag(level)
                }
            }
            .pickerStyle(.segmented)

            personalBest

            Spacer()

            Button(action: onPlay) {
                Text("שחק")
                    .font(.title2.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.roundedRectangle(radius: Theme.corner))
            .controlSize(.large)

            Button {
                showsRules = true
            } label: {
                Label("איך משחקים?", systemImage: "questionmark.circle")
            }
        }
        .padding(24)
        .frame(maxWidth: 440)
        .sheet(isPresented: $showsRules) {
            RulesView()
        }
    }

    private var personalBest: some View {
        VStack(spacing: 12) {
            Text("שיא אישי")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack {
                stat("ניקוד", value: store.totalScore(difficulty), icon: "trophy")
                stat("כוכבים", value: store.totalStars(difficulty), icon: "star")
                stat("שלב", value: store.currentLevel(difficulty), icon: "flag")
            }
        }
        .padding()
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.corner))
    }

    private func stat(_ title: LocalizedStringKey, value: Int, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(Theme.accent)
                .accessibilityHidden(true)
            Text(value, format: .number)
                .font(.title2.bold())
                .monospacedDigit()
                .contentTransition(.numericText())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
