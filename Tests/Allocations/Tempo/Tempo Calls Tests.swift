#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Tempo
    import Testing

    extension Allocations {
        @Test func `Tempo counts its calls`() throws {
            let rate = try Rate(2)
            let tempo = Tempo.minute(120)
            let position = try Rational(numerator: 7, denominator: 3)
            let instant = try Rational(numerator: 5, denominator: 4)
            Self.record("Tempo.Meter.init(_:of:)", expected: 0) {
                do { Benchmark.consume(try Tempo.Meter(3)) } catch {}
            }
            Self.record("Tempo.init(minute:meter:beat:)", expected: 13) {
                do { Benchmark.consume(try Tempo(minute: 96, meter: .triple)) } catch {}
            }
            Self.record("Tempo.minute(_:meter:beat:)", expected: 13) { Benchmark.consume(Tempo.minute(96, meter: .triple)) }
            Self.record("Tempo.init(_:meter:beat:)", expected: 0) { Benchmark.consume(Tempo(rate, meter: .duple)) }
            Self.record("Tempo.instant(_:)", expected: 0) { Benchmark.consume(tempo.instant(3)) }
            Self.record("Tempo.instant(_:over:)", expected: 21) {
                do { Benchmark.consume(try tempo.instant(1, over: 3)) } catch {}
            }
            Self.record("Tempo.downbeat(from:origin:)", expected: 99) { Benchmark.consume(tempo.downbeat(from: instant, origin: .zero)) }
            Self.record("Tempo.instant(at:)", expected: 18) { Benchmark.consume(tempo.instant(at: position)) }
            Self.record("Tempo.instant(bars:)", expected: 33) { Benchmark.consume(tempo.instant(bars: position)) }
            Self.record("Tempo.landing(from:)", expected: 41) { Benchmark.consume(tempo.landing(from: instant)) }
            Self.record("Tempo.position(at:)", expected: 13) { Benchmark.consume(tempo.position(at: instant)) }
            let meter = Tempo.Meter.common
            Self.record("Tempo.duration(of:)", expected: 0) { Benchmark.consume(tempo.duration(of: .eighth)) }
            Self.record("Tempo.Meter.compound", expected: 0) { Benchmark.consume(meter.compound) }
            Self.record("Tempo.Meter.wholes", expected: 0) { Benchmark.consume(meter.wholes) }
            Self.record("Tempo.bar", expected: 16) { Benchmark.consume(tempo.bar) }
            Self.record("Tempo.period", expected: 3) { Benchmark.consume(tempo.period) }
        }
    }
#endif
