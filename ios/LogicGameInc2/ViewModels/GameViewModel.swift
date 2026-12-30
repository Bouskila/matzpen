import Foundation
import Observation

/// מצב המסך של משחק יחיד. עוטף את GameEngine ואינו תלוי ב-SwiftUI.
@MainActor
@Observable
final class GameViewModel {
    private(set) var engine: GameEngine
    /// זווית החץ של כל אריח ברבעי סיבוב, במצטבר, כדי שהאנימציה לא תקפוץ אחורה.
    private(set) var arrowTurns: [Int]
    private(set) var hintedTile: Int?
    private(set) var message: String?
    /// נקבע פעם אחת, ברגע הניצחון.
    private(set) var result: LevelResult?

    @ObservationIgnored private let store: ProgressStore

    init(difficulty: Difficulty, levelNumber: Int, store: ProgressStore) {
        let engine = GameEngine(level: LevelGenerator.level(difficulty, number: levelNumber))
        self.engine = engine
        self.arrowTurns = engine.board.tiles.map(\.arrow.rawValue)
        self.store = store
    }

    var levelNumber: Int { engine.level.number }
    var difficulty: Difficulty { engine.level.difficulty }
    var board: Board { engine.board }
    var movesLeft: Int { engine.movesLeft }
    var par: Int { engine.level.par }
    var status: GameStatus { engine.status }
    var canUndo: Bool { engine.canUndo }
    var canRestart: Bool { engine.canUndo }

    func press(_ index: Int) {
        guard engine.press(index) != nil else {
            Haptics.error()
            return
        }
        arrowTurns[index] += 1
        clearHint()
        switch engine.status {
        case .playing:
            Haptics.move()
        case .won:
            if result == nil { result = store.record(engine) }
            Haptics.success()
        case .lost:
            Haptics.error()
        }
    }

    func undo() {
        guard let index = engine.history.last, engine.undo() != nil else {
            Haptics.error()
            return
        }
        arrowTurns[index] -= 1
        clearHint()
        Haptics.move()
    }

    func requestHint() {
        // רמז שכבר מוצג לא נספר פעם נוספת.
        guard hintedTile == nil, let hint = engine.requestHint() else { return }
        switch hint {
        case .press(let index):
            hintedTile = index
            message = String(localized: "רמז: לחצו על האריח המסומן")
        case .undo:
            message = String(localized: "מכאן כבר קשה להגיע לפתרון. כדאי לבטל מהלך.")
            Haptics.error()
        }
    }

    /// אתחול השלב הנוכחי. שימוש ברמזים נשמר.
    func restart() {
        guard status != .won else { return }
        engine.restart()
        // חזרה לכיוון ההתחלתי בדרך הקצרה.
        for (index, tile) in engine.board.tiles.enumerated() {
            let delta = ((tile.arrow.rawValue - arrowTurns[index]) % 4 + 4) % 4
            arrowTurns[index] += delta == 3 ? -1 : delta
        }
        clearHint()
        Haptics.move()
    }

    /// משחק חוזר בשלב שהושלם, כניסיון חדש לגמרי.
    func replay() {
        load(levelNumber)
    }

    func nextLevel() {
        load(levelNumber + 1)
    }

    private func load(_ number: Int) {
        engine = GameEngine(level: LevelGenerator.level(difficulty, number: number))
        arrowTurns = engine.board.tiles.map(\.arrow.rawValue)
        result = nil
        clearHint()
    }

    private func clearHint() {
        hintedTile = nil
        message = nil
    }
}
