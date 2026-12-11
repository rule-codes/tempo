@frozen public struct Tempo: Hashable, Sendable {
    public var rate: Rate

    public var meter: Meter

    public init(_ rate: Rate, meter: Meter = .common) {
        self.rate = rate
        self.meter = meter
    }
}

extension Tempo {
    public init(minute beats: Integer, meter: Meter = .common) throws(Rate.Error) {
        self.init(try Rate(beats, per: 60), meter: meter)
    }

    public static func minute(_ beats: Integer, meter: Meter = .common) -> Self {
        do throws(Rate.Error) {
            return try Self(minute: beats, meter: meter)
        } catch {
            preconditionFailure("a tempo is more than no beats a minute")
        }
    }
}

extension Tempo {
    public var period: Rational { rate.period }

    public var bar: Rational { Rational(Integer(Int(bitPattern: meter.beats))) * period }

    public func instant(at position: Rational) -> Rational { rate.instant(at: position) }

    public func instant(_ count: Integer, over parts: Integer = 1) -> Rational { rate.instant(count, over: parts) }

    public func position(at instant: Rational) -> Rational { rate.position(at: instant) }

    public func landing(from instant: Rational) -> Rational { rate.start(of: rate.started(before: instant)) }

    public func instant(bars position: Rational) -> Rational { position * bar }

    public func downbeat(from instant: Rational, origin: Rational = .zero) -> Rational {
        do throws(Rational.Error) {
            return origin + Rational(try (instant - origin).divided(by: bar).ceiling) * bar
        } catch {
            preconditionFailure("a bar lasts longer than no time")
        }
    }
}
