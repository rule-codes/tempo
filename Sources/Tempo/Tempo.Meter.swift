extension Tempo {
    /// How beats are grouped into bars: so many beats to a bar, at least one.
    public struct Meter: Hashable, Sendable {
        /// Beats in one bar.
        public let beats: Cardinal

        /// Fails with `.empty` for a bar of no beats.
        public init(_ beats: Cardinal) throws(Error) {
            guard beats > .zero else { throw .empty }
            self.beats = beats
        }
    }
}

extension Tempo.Meter {
    /// Four beats to a bar.
    public static let common = Self.beats(4)

    /// Three beats to a bar.
    public static let triple = Self.beats(3)

    /// Two beats to a bar.
    public static let duple = Self.beats(2)

    private static func beats(_ count: Cardinal) -> Self {
        do throws(Error) {
            return try Self(count)
        } catch {
            preconditionFailure("a bar of more than no beats is a meter")
        }
    }
}
