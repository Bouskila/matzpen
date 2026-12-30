import Foundation
import Observation

struct LevelResult: Equatable {
    let difficulty: Difficulty
    let levelNumber: Int
    let stars: Int
    let movesUsed: Int
    let par: Int
    let score: Int
    let hintsUsed: Int
    let isNewBest: Bool
}

/// שמירת התקדמות ושיאים ב-UserDefaults.
@MainActor
@Observable
final class ProgressStore {
    private struct Snapshot: Codable {
        var unlocked: [String: Int] = [:]
        var bestScores: [String: Int] = [:]
        var bestStars: [String: Int] = [:]
    }

    private static let key = "progress.v1"
    private let defaults: UserDefaults
    private var snapshot: Snapshot

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        snapshot = defaults.data(forKey: Self.key)
            .flatMap { try? JSONDecoder().decode(Snapshot.self, from: $0) } ?? Snapshot()
    }

    /// השלב הבא לשחק ברמת הקושי.
    func currentLevel(_ difficulty: Difficulty) -> Int {
        snapshot.unlocked[difficulty.rawValue] ?? 1
    }

    /// שיא אישי: סכום הניקוד הטוב ביותר של כל השלבים.
    func totalScore(_ difficulty: Difficulty) -> Int {
        total(snapshot.bestScores, difficulty)
    }

    func totalStars(_ difficulty: Difficulty) -> Int {
        total(snapshot.bestStars, difficulty)
    }

    /// רושם ניצחון ומחזיר את סיכום השלב.
    func record(_ engine: GameEngine) -> LevelResult {
        let level = engine.level
        let id = "\(level.difficulty.rawValue).\(level.number)"
        let isNewBest = engine.score > (snapshot.bestScores[id] ?? 0)
        snapshot.bestScores[id] = max(engine.score, snapshot.bestScores[id] ?? 0)
        snapshot.bestStars[id] = max(engine.stars, snapshot.bestStars[id] ?? 0)
        snapshot.unlocked[level.difficulty.rawValue] =
            max(currentLevel(level.difficulty), level.number + 1)
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: Self.key)
        }
        return LevelResult(difficulty: level.difficulty, levelNumber: level.number,
                           stars: engine.stars, movesUsed: engine.movesUsed, par: level.par,
                           score: engine.score, hintsUsed: engine.hintsUsed, isNewBest: isNewBest)
    }

    private func total(_ values: [String: Int], _ difficulty: Difficulty) -> Int {
        values.filter { $0.key.hasPrefix(difficulty.rawValue + ".") }.values.reduce(0, +)
    }
}
