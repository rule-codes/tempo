import Tempo
import Testing

enum `Tempo Tests` {}

extension `Tempo Tests` {
    @Suite
    struct `A tempo lays beats and bars end to end from instant zero` {}
}

extension `Tempo Tests`.`A tempo lays beats and bars end to end from instant zero` {
    @Test
    func `beats a minute are beats a sixtieth of a second`() throws {
        let tempo = Tempo.minute(120)
        #expect(tempo.rate == (try Rate(2)))
        #expect(tempo.period == (try Rational(numerator: 1, denominator: 2)))
        #expect(tempo.bar == 2)
        #expect(Tempo.minute(72, meter: .triple).bar == (try Rational(numerator: 5, denominator: 2)))
        #expect(throws: Rate.Error.nonpositive) { try Tempo(minute: 0) }
    }

    @Test
    func `a meter has at least one beat`() throws {
        #expect(throws: Tempo.Meter.Error.empty) { try Tempo.Meter(0) }
        #expect(Tempo.Meter.common.beats == 4)
        #expect(try Tempo.Meter(7).beats == 7)
    }

    @Test
    func `an instant and a position are each other's inverse`() throws {
        let tempo = Tempo.minute(96)
        try (-20...20).forEach { numerator in
            let position = try Rational(numerator: Integer(numerator), denominator: 3)
            #expect(tempo.position(at: tempo.instant(at: position)) == position)
        }
        #expect(tempo.instant(3) == tempo.instant(at: 3))
        #expect(tempo.instant(1, over: 2) * 2 == tempo.period)
        #expect(tempo.instant(bars: 2) == tempo.instant(8))
    }

    @Test
    func `a landing is the first beat at or after an instant`() throws {
        let tempo = Tempo.minute(100)
        (-8...8).forEach { beat in
            let start = tempo.instant(Integer(beat))
            #expect(tempo.landing(from: start) == start)
            #expect(tempo.landing(from: start + tempo.instant(1, over: 7)) == tempo.instant(Integer(beat + 1)))
            #expect(tempo.landing(from: start - tempo.instant(1, over: 7)) == start)
        }
    }

    @Test
    func `a downbeat is the first bar's start at or after an instant, the bars counted from an origin`() throws {
        let tempo = Tempo.minute(100, meter: .triple)
        let origin = try #require(Rational("3/10"))
        (-4...4).forEach { bar in
            let start = origin + tempo.instant(bars: Rational(bar))
            #expect(tempo.downbeat(from: start, origin: origin) == start)
            #expect(tempo.downbeat(from: start + tempo.instant(1, over: 7), origin: origin) == start + tempo.bar)
            #expect(tempo.downbeat(from: start - tempo.instant(1, over: 7), origin: origin) == start)
        }
        #expect(tempo.downbeat(from: tempo.instant(1)) == tempo.bar)
        #expect(tempo.downbeat(from: .zero) == .zero)
    }
}
