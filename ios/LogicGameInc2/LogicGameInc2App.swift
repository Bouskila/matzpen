import SwiftUI

@main
@MainActor
struct LogicGameInc2App: App {
    private enum Screen: Equatable {
        case home
        case game(Difficulty, level: Int)
    }

    @State private var store = ProgressStore()
    @State private var screen: Screen = .home
    @AppStorage("difficulty") private var difficulty: Difficulty = .easy

    var body: some Scene {
        WindowGroup {
            ZStack {
                Theme.background.ignoresSafeArea()

                switch screen {
                case .home:
                    HomeView(store: store, difficulty: $difficulty) {
                        screen = .game(difficulty, level: store.currentLevel(difficulty))
                    }
                    .transition(.opacity)

                case let .game(gameDifficulty, level):
                    GameView(difficulty: gameDifficulty, levelNumber: level, store: store) {
                        screen = .home
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                }
            }
            .animation(.easeInOut(duration: 0.3), value: screen)
            .tint(Theme.accent)
        }
    }
}
