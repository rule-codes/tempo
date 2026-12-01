/// Beats over time: a steady pulse of beats at an exact rate, grouped into bars by its meter.
///
/// Beat zero starts at instant zero. Instants are `Rational`s in the unit the rate is per, seconds for a tempo made
/// with `minute(_:meter:)`.
public struct Tempo: Hashable, Sendable {
    /// Beats in one unit of time: 2 a second at a hundred and twenty a minute.
    public var rate: Rate

    /// How the beats are grouped into bars.
    public var meter: Meter

    public init(_ rate: Rate, meter: Meter = .common) {
        self.rate = rate
        self.meter = meter
    }
}

extension Tempo {
    /// `beats` a minute, counted in seconds. Fails with `Rate.Error.nonpositive` for no beats or fewer.
    public init(minute beats: Integer, meter: Meter = .common) throws(Rate.Error) {
        self.init(try Rate(beats, per: 60), meter: meter)
    }

    /// `beats` a minute, counted in seconds, for a tempo written in the source. It traps for no beats or fewer.
    public static func minute(_ beats: Integer, meter: Meter = .common) -> Self {
        do throws(Rate.Error) {
            return try Self(minute: beats, meter: meter)
        } catch {
            preconditionFailure("a tempo is more than no beats a minute")
        }
    }
}

extension Tempo {
    /// How long one beat lasts.
    public var period: Rational { rate.period }

    /// How long one bar lasts: the meter's beats, each a period long.
    public var bar: Rational { Rational(Integer(Int(bitPattern: meter.beats))) * period }

    /// The instant `position` beats after instant zero, for any fraction of a beat.
    public func instant(at position: Rational) -> Rational { rate.instant(at: position) }

    /// The instant `count` beats after instant zero, or that many of the equal parts a beat is cut into. It traps
    /// for no parts.
    public func instant(_ count: Integer, over parts: Integer = 1) -> Rational { rate.instant(count, over: parts) }

    /// How many beats `instant` is after instant zero, as an exact fraction: the inverse of `instant(at:)`.
    public func position(at instant: Rational) -> Rational { rate.position(at: instant) }

    /// The instant of the first beat at or after `instant`: `instant` itself when a beat starts there.
    public func landing(from instant: Rational) -> Rational { rate.start(of: rate.started(before: instant)) }

    /// The instant `position` bars after instant zero, for any fraction of a bar.
    public func instant(bars position: Rational) -> Rational { position * bar }

    /// The start of the first bar at or after `instant`, the bars counted from `origin`: `instant` itself when a
    /// bar starts there, the next bar's start anywhere inside a bar, before `origin` as well as after it.
    public func downbeat(from instant: Rational, origin: Rational = .zero) -> Rational {
        do throws(Rational.Error) {
            return origin + Rational(try (instant - origin).divided(by: bar).ceiling) * bar
        } catch {
            preconditionFailure("a bar lasts longer than no time")
        }
    }
}
