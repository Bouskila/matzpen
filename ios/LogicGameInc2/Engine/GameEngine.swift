public enum GameStatus: Equatable, Sendable {
    case playing, won, lost
}

public enum Hint: Equatable, Sendable {
    /// לחיצה על האריח הזה מקרבת לפתרון שאפשר להשלים במהלכים שנותרו.
    case press(Int)
    /// מהמצב הנוכחי הפתרון הידוע ארוך מדי, ולכן כדאי לבטל מהלך.
    case undo
}

public struct GameEngine: Sendable {
    /// 4 סיבובי חץ כפול 3 רמות טעינה: אחרי 12 לחיצות על אריח הלוח חוזר לעצמו.
    static let pressPeriod = 12

    public let level: Level
    public private(set) var board: Board
    public private(set) var history: [Int] = []
    public private(set) var hintsUsed = 0
    /// לחיצות שנותרו בכל אריח כדי להגיע לפתרון. לחיצות על אריחים שונים
    /// מתחלפות בסדר, ולכן מספיק לספור אותן.
    private var remaining: [Int]

    public init(level: Level) {
        self.level = level
        self.board = level.board
        self.remaining = level.solution
    }

    public var movesUsed: Int { history.count }
    public var movesLeft: Int { level.moveLimit - movesUsed }
    public var canUndo: Bool { !history.isEmpty && status != .won }

    public var status: GameStatus {
        if board.isSolved { return .won }
        return movesLeft > 0 ? .playing : .lost
    }

    /// מחזיר את האריחים שהשתנו, או nil אם המהלך אינו חוקי.
    @discardableResult
    public mutating func press(_ index: Int) -> [Int]? {
        guard status == .playing, board.tiles.indices.contains(index) else { return nil }
        history.append(index)
        remaining[index] = (remaining[index] + Self.pressPeriod - 1) % Self.pressPeriod
        return board.press(index)
    }

    /// ביטול המהלך האחרון (מותר גם אחרי פסילה). מחזיר את האריחים שהשתנו.
    @discardableResult
    public mutating func undo() -> [Int]? {
        guard canUndo, let index = history.popLast() else { return nil }
        remaining[index] = (remaining[index] + 1) % Self.pressPeriod
        return board.unpress(index)
    }

    public mutating func restart() {
        board = level.board
        remaining = level.solution
        history = []
        // hintsUsed נשמר בכוונה, כדי שאתחול לא ימחק שימוש ברמזים.
    }

    /// מחזיר nil כשהמשחק הסתיים בניצחון.
    public mutating func requestHint() -> Hint? {
        guard status != .won else { return nil }
        guard remaining.reduce(0, +) <= movesLeft,
              let index = remaining.firstIndex(where: { $0 > 0 }) else { return .undo }
        hintsUsed += 1
        return .press(index)
    }

    /// 0 עד לניצחון. שימוש ברמז מגביל ל-2 כוכבים.
    public var stars: Int {
        guard status == .won else { return 0 }
        let byMoves = movesUsed <= level.par ? 3 : (movesUsed <= level.par + 2 ? 2 : 1)
        return hintsUsed > 0 ? min(byMoves, 2) : byMoves
    }

    public var score: Int {
        guard status == .won else { return 0 }
        return (stars * 100 + movesLeft * 10) * level.difficulty.scoreMultiplier
    }
}
