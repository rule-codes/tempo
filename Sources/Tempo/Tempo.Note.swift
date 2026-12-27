extension Tempo {
    @frozen public struct Note: Hashable {
        public let wholes: Rational

        public init(_ wholes: Rational) throws(Error) {
            guard wholes.polarity == .positive else { throw .nonpositive }
            self.wholes = wholes
        }
    }
}

extension Tempo.Note {
    public static var whole: Self { Self(positive: .one) }

    public static var half: Self { Self(positive: .half) }

    public static var quarter: Self { Self.half.halved }

    public static var eighth: Self { Self.quarter.halved }

    public static var sixteenth: Self { Self.eighth.halved }

    private var halved: Self { Self(positive: wholes * .half) }

    internal init(positive wholes: Rational) { self.wholes = wholes }

    internal func ratio(to other: Self) -> Rational {
        do throws(Rational.Error) {
            return try wholes.divided(by: other.wholes)
        } catch {
            preconditionFailure()
        }
    }
}

extension Tempo.Note {
    public static func + (lhs: Self, rhs: Self) -> Self { Self(positive: lhs.wholes + rhs.wholes) }

    public func dotted(_ dots: UInt8 = 1) -> Self {
        var (sum, added) = (wholes, wholes)
        for _ in 0..<dots {
            added *= .half
            sum += added
        }
        return Self(positive: sum)
    }

    public func tuplet(_ count: Cardinal, in space: Cardinal) throws(Error) -> Self {
        let ratio: Rational
        do throws(Rational.Error) {
            ratio = try Rational(numerator: UInt(space), denominator: UInt(count))
        } catch {
            throw .nonpositive
        }
        return try Self(wholes * ratio)
    }
}
