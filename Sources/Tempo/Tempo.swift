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
}

extension Tempo {
    public var period: Rational { rate.period }

    public var bar: Rational { duration(of: meter.length) }

    public func duration(of note: Note) -> Rational { note.ratio(to: beat) * period }

    public func instant(at position: Rational) -> Rational { rate.instant(at: position) }

    public func instant(_ count: Integer) -> Rational { rate.instant(count) }

    public func instant(_ count: Integer, over parts: Integer) throws(Rational.Error) -> Rational {
        try rate.instant(count, over: parts)
    }

    public func position(at instant: Rational) -> Rational { rate.position(at: instant) }

    public func landing(from instant: Rational) -> Rational { rate.start(of: rate.started(before: instant)) }

    public func instant(bars position: Rational) -> Rational { position * bar }

    public func downbeat(from instant: Rational, origin: Rational = .zero) -> Rational {
        let bars = position(at: instant - origin) * beat.ratio(to: meter.length)
        return origin + Rational(bars.ceiling) * bar
    }
}
