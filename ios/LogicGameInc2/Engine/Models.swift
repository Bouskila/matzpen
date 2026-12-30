// שכבת המודל. ללא תלות ב-UI.

public enum Direction: Int, CaseIterable, Codable, Sendable {
    case up, right, down, left

    public var rotatedClockwise: Direction { Direction(rawValue: (rawValue + 1) % 4)! }
    public var rotatedCounterClockwise: Direction { Direction(rawValue: (rawValue + 3) % 4)! }

    var offset: (row: Int, col: Int) {
        switch self {
        case .up: return (-1, 0)
        case .right: return (0, 1)
        case .down: return (1, 0)
        case .left: return (0, -1)
        }
    }
}

public struct Tile: Equatable, Codable, Sendable {
    /// טעינה בין 0 ל-2. אריח "כבוי" = 0.
    public var charge: Int
    public var arrow: Direction

    public init(charge: Int, arrow: Direction) {
        self.charge = charge
        self.arrow = arrow
    }
}

public struct Board: Equatable, Codable, Sendable {
    public let size: Int
    /// שורה אחר שורה. עמודה 0 היא תמיד השמאלית, גם בממשק RTL.
    public private(set) var tiles: [Tile]

    public init(size: Int, tiles: [Tile]) {
        precondition(tiles.count == size * size)
        self.size = size
        self.tiles = tiles
    }

    public var isSolved: Bool { tiles.allSatisfy { $0.charge == 0 } }

    /// האריח שאליו מצביע החץ, או nil אם הוא מצביע אל מחוץ ללוח.
    public func target(of index: Int) -> Int? {
        let offset = tiles[index].arrow.offset
        let row = index / size + offset.row
        let col = index % size + offset.col
        guard (0..<size).contains(row), (0..<size).contains(col) else { return nil }
        return row * size + col
    }

    /// מוסיף טעינה לאריח וליעד של החץ, ואז מסובב את החץ. מחזיר את האריחים שהשתנו.
    @discardableResult
    mutating func press(_ index: Int) -> [Int] {
        let affected = [index] + (target(of: index).map { [$0] } ?? [])
        for i in affected { tiles[i].charge = (tiles[i].charge + 1) % 3 }
        tiles[index].arrow = tiles[index].arrow.rotatedClockwise
        return affected
    }

    /// ההופכי המדויק של press.
    @discardableResult
    mutating func unpress(_ index: Int) -> [Int] {
        tiles[index].arrow = tiles[index].arrow.rotatedCounterClockwise
        let affected = [index] + (target(of: index).map { [$0] } ?? [])
        for i in affected { tiles[i].charge = (tiles[i].charge + 2) % 3 }
        return affected
    }

    mutating func negateCharges() {
        for i in tiles.indices { tiles[i].charge = (3 - tiles[i].charge) % 3 }
    }
}

public enum Difficulty: String, CaseIterable, Codable, Identifiable, Sendable {
    case easy, medium, hard

    public var id: String { rawValue }

    public var boardSize: Int {
        switch self {
        case .easy: return 3
        case .medium: return 4
        case .hard: return 5
        }
    }

    /// מספר הלחיצות בפתרון שממנו נבנה השלב.
    public func par(forLevel level: Int) -> Int {
        let step = (max(level, 1) - 1) / 4
        switch self {
        case .easy: return min(2 + step, 5)
        case .medium: return min(4 + step, 8)
        case .hard: return min(7 + step, 12)
        }
    }

    /// מהלכים נוספים מעבר ליעד לפני פסילה.
    public var extraMoves: Int { self == .hard ? 5 : 4 }

    public var scoreMultiplier: Int {
        switch self {
        case .easy: return 1
        case .medium: return 2
        case .hard: return 3
        }
    }
}

public struct Level: Equatable, Codable, Sendable {
    public let difficulty: Difficulty
    public let number: Int
    public let board: Board
    /// כמה פעמים ללחוץ על כל אריח בפתרון ידוע.
    public let solution: [Int]

    public var par: Int { solution.reduce(0, +) }
    public var moveLimit: Int { par + difficulty.extraMoves }
}
