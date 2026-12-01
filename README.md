# tempo

Private until the film packages are shown together.

Use this package when things happen on beats and you must say exactly when: a film cut to music, a score laid on its bars. Start from `Tempo`, a `Rate` of beats in a unit of time and the `Tempo.Meter` that groups them into bars, and ask it when a beat starts, how many beats an instant is from zero, where the next beat lands and where the next bar starts. Instants are `Rational`s in the unit the rate is per; `Tempo.minute(_:)` counts in seconds. When you only need ticks at a rate, with no bars, use `Rate` from swift-rate.

## Laws

- A tempo's rate is positive, as every `Rate` is, and a meter has at least one beat: `Tempo.Meter(_:)` fails with `.empty` for none.
- Beat zero starts at instant zero, and beat `n` starts `n` periods later; `instant(at:)` and `position(at:)` are each other's inverse, exactly, as they are for the rate.
- A bar lasts the meter's beats: `bar` is `meter.beats` periods, and `instant(bars:)` is that many bars from zero.
- `landing(from:)` is the first beat at or after an instant: the instant itself where a beat starts, the next beat's start anywhere inside a beat.
- `downbeat(from:origin:)` is the first bar's start at or after an instant, the bars laid end to end from an origin (instant zero unless given) both ways: the instant itself where a bar starts, the next bar's start anywhere inside a bar.
- Nothing rounds: instants are `Rational`s and positions are exact fractions of a beat.
