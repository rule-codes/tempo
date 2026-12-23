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
    public static var whole: Self { Self.fraction(of: 1) }

    public static var half: Self { Self.fraction(of: 2) }

    public static var quarter: Self { Self.fraction(of: 4) }

    public static var eighth: Self { Self.fraction(of: 8) }

    public static var sixteenth: Self { Self.fraction(of: 16) }

    private static func fraction(of parts: Integer) -> Self {
        do throws(Rational.Error) {
            return Self.positive(try Rational(numerator: 1, denominator: parts))
        } catch {
            preconditionFailure()
        }
    }

    internal static func positive(_ wholes: Rational) -> Self {
        do throws(Error) {
            return try Self(wholes)
        } catch {
            preconditionFailure()
        }
    }
}

extension Tempo.Note {
    public static func + (lhs: Self, rhs: Self) -> Self { Self.positive(lhs.wholes + rhs.wholes) }

    public func dotted(_ dots: Cardinal = .one) -> Self {
        do throws(Rational.Error) {
            let last = try Rational.half.raised(to: Integer(Int(bitPattern: dots)))
            return Self.positive(wholes * (Rational(2 as Integer) - last))
        } catch {
            preconditionFailure()
        }
    }

    public func tuplet(_ count: Cardinal, in space: Cardinal) throws(Error) -> Self {
        guard count > .zero, space > .zero else { throw .nonpositive }
        do throws(Rational.Error) {
            let ratio = try Rational(
                numerator: Integer(Int(bitPattern: space)),
                denominator: Integer(Int(bitPattern: count))
            )
            return Self.positive(wholes * ratio)
        } catch {
            preconditionFailure()
        }
    }
}
