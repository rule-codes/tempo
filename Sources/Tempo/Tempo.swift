@frozen public struct Tempo: Hashable {
    public var rate: Rate

    public var meter: Meter

    public var beat: Note

    public init(_ rate: Rate, meter: Meter = .common, beat: Note? = nil) {
        self.rate = rate
        self.meter = meter
        self.beat = beat ?? meter.beat
    }
}

extension Tempo {
    public init(minute beats: Integer, meter: Meter = .common, beat: Note? = nil) throws(Rate.Error) {
        self.init(try Rate(beats, per: 60), meter: meter, beat: beat)
    }

    public static func minute(_ beats: Integer, meter: Meter = .common, beat: Note? = nil) -> Self {
        do throws(Rate.Error) {
            return try Self(minute: beats, meter: meter, beat: beat)
        } catch {
            preconditionFailure()
        }
    }
}

extension Tempo {
    public var period: Rational { rate.period }

    public var bar: Rational { duration(meter.wholes) }

    public func duration(of note: Note) -> Rational { duration(note.wholes) }

    private func duration(_ wholes: Rational) -> Rational {
        do throws(Rational.Error) {
            return try wholes.divided(by: beat.wholes) * period
        } catch {
            preconditionFailure("a note is longer than nothing")
        }
    }

    public func instant(at position: Rational) -> Rational { rate.instant(at: position) }

    public func instant(_ count: Integer) -> Rational { rate.instant(count) }

    public func instant(_ count: Integer, over parts: Integer) throws(Rational.Error) -> Rational {
        try rate.instant(count, over: parts)
    }

    public func position(at instant: Rational) -> Rational { rate.position(at: instant) }

    public func landing(from instant: Rational) -> Rational { rate.start(of: rate.started(before: instant)) }

    public func instant(bars position: Rational) -> Rational { position * bar }

    public func downbeat(from instant: Rational, origin: Rational = .zero) -> Rational {
        do throws(Rational.Error) {
            return origin + Rational(try (instant - origin).divided(by: bar).ceiling) * bar
        } catch {
            preconditionFailure()
        }
    }
}
