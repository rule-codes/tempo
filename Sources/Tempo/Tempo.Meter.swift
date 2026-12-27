extension Tempo {
    @frozen public struct Meter: Hashable {
        public let beats: Cardinal

        public let beat: Note

        public init(_ beats: Cardinal, of beat: Note = .quarter) throws(Error) {
            guard beats > .zero else { throw .empty }
            self.beats = beats
            self.beat = beat
        }
    }
}

extension Tempo.Meter {
    public static func signature(_ count: Cardinal, over unit: Tempo.Note) throws(Error) -> Self {
        let written = UInt(count)
        guard written > 3, written.isMultiple(of: 3) else { return try Self(count, of: unit) }
        return try Self(Cardinal(written / 3), of: unit + unit + unit)
    }

    public var compound: Bool { beat.wholes.numerator.exactly(Int.self)?.isMultiple(of: 3) == true }

    public var wholes: Rational { length.wholes }

    internal var length: Tempo.Note { Tempo.Note(positive: Rational(UInt(beats)) * beat.wholes) }
}

extension Tempo.Meter {
    public static let common = Self(counting: 4)

    public static let triple = Self(counting: 3)

    public static let duple = Self(counting: 2)

    private init(counting quarters: Cardinal) {
        self.beats = quarters
        self.beat = .quarter
    }
}
