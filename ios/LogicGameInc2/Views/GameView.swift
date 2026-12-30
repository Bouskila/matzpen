import SwiftUI

// MainActor על כל הטיפוס, כי גם תכונות העזר ניגשות ל-view model.
@MainActor
struct GameView: View {
    @State private var model: GameViewModel
    /// מסך הסיום מוצג בהשהיה קצרה, כדי שרואים את המהלך האחרון.
    @State private var showsResult = false

    private let onExit: () -> Void

    init(difficulty: Difficulty, levelNumber: Int, store: ProgressStore, onExit: @escaping () -> Void) {
        _model = State(initialValue: GameViewModel(difficulty: difficulty,
                                                   levelNumber: levelNumber,
                                                   store: store))
        self.onExit = onExit
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            game
                .accessibilityHidden(showsResult)

            if showsResult, let result = model.result {
                ZStack {
                    Theme.background.ignoresSafeArea()
                    LevelCompleteView(result: result,
                                      onNext: { closeResult { model.nextLevel() } },
                                      onReplay: { closeResult { model.replay() } },
                                      onHome: onExit)
                }
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .task(id: model.result) {
            guard model.result != nil else { return }
            try? await Task.sleep(for: .milliseconds(700))
            guard !Task.isCancelled else { return }
            withAnimation { showsResult = true }
        }
        .onChange(of: model.message) { _, message in
            if let message { AccessibilityNotification.Announcement(message).post() }
        }
        .onChange(of: model.status) { _, status in
            if status == .lost { AccessibilityNotification.Announcement(String(localized: "נגמרו המהלכים")).post() }
        }
    }

    private var game: some View {
        VStack(spacing: 20) {
            topBar
            stats

            Spacer(minLength: 0)

            BoardView(board: model.board,
                      arrowTurns: model.arrowTurns,
                      hintedTile: model.hintedTile) { index in
                withAnimation(.snappy) { model.press(index) }
            }
            .id(model.levelNumber)
            .disabled(model.status != .playing)
            .frame(maxWidth: 520)

            Text(model.message ?? " ")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(minHeight: 44)
                .accessibilityHidden(model.message == nil)

            Spacer(minLength: 0)

            if model.status == .lost {
                lostPanel
            } else {
                controls
            }
        }
        .padding()
    }

    private var topBar: some View {
        HStack {
            Button(action: onExit) {
                Image(systemName: "chevron.backward")
                    .font(.title3.bold())
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("יציאה")

            Spacer()

            VStack(spacing: 2) {
                Text("שלב \(model.levelNumber)")
                    .font(.title2.bold())
                Text(model.difficulty.title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            Spacer()

            Button {
                withAnimation(.snappy) { model.restart() }
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.title3.bold())
                    .frame(width: 44, height: 44)
            }
            .disabled(!model.canRestart)
            .accessibilityLabel("התחלה מחדש")
        }
        .tint(Theme.accent)
    }

    private var stats: some View {
        HStack(spacing: 12) {
            stat(title: "מהלכים שנותרו", value: model.movesLeft)
            stat(title: "יעד", value: model.par)
        }
        .frame(maxWidth: 520)
    }

    private func stat(title: LocalizedStringKey, value: Int) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("\(value)")
                .font(.title.bold().monospacedDigit())
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.corner))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue("\(value)")
    }

    private var controls: some View {
        HStack(spacing: 12) {
            undoButton

            Button {
                withAnimation(.snappy) { model.requestHint() }
            } label: {
                Label("רמז", systemImage: "lightbulb")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(model.status != .playing)
            .accessibilityHint("שימוש ברמז מגביל את השלב לשני כוכבים")
        }
        .controlSize(.large)
        .tint(Theme.accent)
        .frame(maxWidth: 520)
    }

    private var lostPanel: some View {
        VStack(spacing: 12) {
            Text("נגמרו המהלכים")
                .font(.title3.bold())
                .accessibilityAddTraits(.isHeader)

            HStack(spacing: 12) {
                undoButton

                Button {
                    withAnimation(.snappy) { model.restart() }
                } label: {
                    Label("התחלה מחדש", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .controlSize(.large)
        .tint(Theme.accent)
        .frame(maxWidth: 520)
    }

    private var undoButton: some View {
        Button {
            withAnimation(.snappy) { model.undo() }
        } label: {
            Label("ביטול מהלך", systemImage: "arrow.uturn.backward")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .disabled(!model.canUndo)
    }

    private func closeResult(then action: () -> Void) {
        withAnimation {
            showsResult = false
            action()
        }
    }
}
