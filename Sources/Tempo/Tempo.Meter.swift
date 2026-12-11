extension Tempo {
    @frozen public struct Meter: Hashable, Sendable {
        public let beats: Cardinal

        public init(_ beats: Cardinal) throws(Error) {
            guard beats > .zero else { throw .empty }
            self.beats = beats
        }
    }
}

extension Tempo.Meter {
    public static let common = Self.beats(4)

    public static let triple = Self.beats(3)

    public static let duple = Self.beats(2)

    private static func beats(_ count: Cardinal) -> Self {
        do throws(Error) {
            return try Self(count)
        } catch {
            preconditionFailure("a bar of more than no beats is a meter")
        }
    }
}
