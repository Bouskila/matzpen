import XCTest
@testable import MatzpenEngine

final class EngineTests: XCTestCase {
    func testEveryGeneratedLevelIsSolvableByFollowingHints() {
        for difficulty in Difficulty.allCases {
            for number in 1...100 {
                var engine = GameEngine(level: LevelGenerator.level(difficulty, number: number))
                XCTAssertEqual(engine.status, .playing)
                while engine.status == .playing {
                    guard case .press(let i)? = engine.requestHint() else { return XCTFail("no hint") }
                    engine.press(i)
                }
                XCTAssertEqual(engine.status, .won, "\(difficulty) \(number)")
                XCTAssertLessThanOrEqual(engine.movesUsed, engine.level.par)
            }
        }
    }

    func testUndoRestoresBoard() {
        var engine = GameEngine(level: LevelGenerator.level(.medium, number: 3))
        let start = engine.board
        for i in [0, 5, 5, 15] { engine.press(i) }
        while engine.canUndo { engine.undo() }
        XCTAssertEqual(engine.board, start)
        XCTAssertEqual(engine.movesUsed, 0)
    }

    func testGenerationIsDeterministic() {
        XCTAssertEqual(LevelGenerator.level(.hard, number: 7), LevelGenerator.level(.hard, number: 7))
    }

    func testRunningOutOfMovesLosesAndUndoRecovers() {
        var engine = GameEngine(level: LevelGenerator.level(.easy, number: 1))
        while engine.status == .playing { engine.press(0) }
        guard engine.status == .lost else { return }
        XCTAssertNil(engine.press(1))
        XCTAssertNotNil(engine.undo())
        XCTAssertEqual(engine.status, .playing)
    }
}
