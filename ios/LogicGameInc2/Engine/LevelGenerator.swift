/// מחולל דטרמיניסטי: אותו (קושי, מספר שלב) מייצר תמיד את אותו לוח.
struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) { state = seed }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

public enum LevelGenerator {
    /// פתרון חוקי מובטח: בוחרים קודם את הלחיצות, ואז קובעים טעינות התחלתיות
    /// שהן בדיוק ההופכי (מודולו 3) של מה שהלחיצות יוסיפו.
    public static func level(_ difficulty: Difficulty, number: Int) -> Level {
        let size = difficulty.boardSize
        let count = size * size
        let par = difficulty.par(forLevel: number)
        let salt = UInt64(difficulty.scoreMultiplier) << 32
        var rng = SeededGenerator(seed: salt | UInt64(max(number, 1)))

        while true {
            let arrows = (0..<count).map { _ in Direction.allCases.randomElement(using: &rng)! }
            var board = Board(size: size, tiles: arrows.map { Tile(charge: 0, arrow: $0) })
            let start = board

            var solution = [Int](repeating: 0, count: count)
            var placed = 0
            while placed < par {
                let i = Int.random(in: 0..<count, using: &rng)
                guard solution[i] < 2 else { continue }
                solution[i] += 1
                placed += 1
            }
            for i in 0..<count {
                for _ in 0..<solution[i] { board.press(i) }
            }
            board.negateCharges()

            let tiles = zip(start.tiles, board.tiles).map { Tile(charge: $1.charge, arrow: $0.arrow) }
            let result = Board(size: size, tiles: tiles)
            if !result.isSolved {
                return Level(difficulty: difficulty, number: number, board: result, solution: solution)
            }
        }
    }
}
