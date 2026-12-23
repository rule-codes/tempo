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
        let written = Int(bitPattern: count)
        guard written > 3, written.isMultiple(of: 3) else { return try Self(count, of: unit) }
        return try Self(Cardinal(UInt(written / 3)), of: Tempo.Note.positive(unit.wholes * Rational(3 as Integer)))
    }

    public var compound: Bool { beat.wholes.numerator.exactly(Int.self)?.isMultiple(of: 3) == true }

    public var wholes: Rational { Rational(Integer(Int(bitPattern: beats))) * beat.wholes }
}

extension Tempo.Meter {
    public static let common = Self.beats(4)

    public static let triple = Self.beats(3)

    public static let duple = Self.beats(2)

    private static func beats(_ count: Cardinal) -> Self {
        do throws(Error) {
            return try Self(count)
        } catch {
            preconditionFailure()
        }
    }
}
