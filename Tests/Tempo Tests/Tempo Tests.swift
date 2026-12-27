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
        for numerator in (-20...20) {
            let position = try Rational(numerator: Integer(numerator), denominator: 3)
            #expect(tempo.position(at: tempo.instant(at: position)) == position)
        }
        #expect(tempo.instant(3) == tempo.instant(at: 3))
        #expect(try tempo.instant(1, over: 2) * 2 == tempo.period)
        #expect(tempo.instant(bars: 2) == tempo.instant(8))
        #expect(throws: Rational.Error.denominator) { try tempo.instant(1, over: 0) }
    }

    @Test
    func `a landing is the first beat at or after an instant`() throws {
        let tempo = Tempo.minute(100)
        for beat in (-8...8) {
            let start = tempo.instant(Integer(beat))
            #expect(tempo.landing(from: start) == start)
            #expect(try tempo.landing(from: start + tempo.instant(1, over: 7)) == tempo.instant(Integer(beat + 1)))
            #expect(try tempo.landing(from: start - tempo.instant(1, over: 7)) == start)
        }
    }

    @Test
    func `a downbeat is the first bar's start at or after an instant, the bars counted from an origin`() throws {
        let tempo = Tempo.minute(100, meter: .triple)
        let origin = try #require(Rational("3/10"))
        for bar in (-4...4) {
            let start = origin + tempo.instant(bars: Rational(bar))
            #expect(tempo.downbeat(from: start, origin: origin) == start)
            #expect(try tempo.downbeat(from: start + tempo.instant(1, over: 7), origin: origin) == start + tempo.bar)
            #expect(try tempo.downbeat(from: start - tempo.instant(1, over: 7), origin: origin) == start)
        }
        #expect(tempo.downbeat(from: tempo.instant(1)) == tempo.bar)
        #expect(tempo.downbeat(from: .zero) == .zero)
    }
}

extension `Tempo Tests` {
    @Suite
    struct `A note is an exact part of a whole note` {}
}

extension `Tempo Tests`.`A note is an exact part of a whole note` {
    @Test
    func `three triplet quarters are a half`() throws {
        let triplet = try Tempo.Note.quarter.tuplet(3, in: 2)
        #expect(triplet + triplet + triplet == .half)
    }

    @Test
    func `a tuplet takes any ratio`() throws {
        let quintuplet = try Tempo.Note.sixteenth.tuplet(5, in: 4)
        #expect(quintuplet.wholes == (try Rational(numerator: 1, denominator: 20)))
        #expect(try Tempo.Note.eighth.tuplet(2, in: 3) == Tempo.Note.eighth.dotted())
        #expect(throws: Tempo.Note.Error.nonpositive) { try Tempo.Note.quarter.tuplet(0, in: 2) }
        #expect(throws: Tempo.Note.Error.nonpositive) { try Tempo.Note.quarter.tuplet(3, in: 0) }
    }

    @Test
    func `each dot adds half of what the dot before it added`() throws {
        #expect(Tempo.Note.quarter.dotted(0) == .quarter)
        #expect(Tempo.Note.quarter.dotted() == .quarter + .eighth)
        #expect(Tempo.Note.quarter.dotted(2).wholes == Tempo.Note.quarter.wholes * (try Rational(numerator: 7, denominator: 4)))
    }

    @Test
    func `a whole note is one whole`() throws {
        #expect(Tempo.Note.whole == (try Tempo.Note(1)))
        #expect(Tempo.Note.half + .half == .whole)
    }

    @Test
    func `a note is longer than nothing`() {
        #expect(throws: Tempo.Note.Error.nonpositive) { try Tempo.Note(.zero) }
        #expect(throws: Tempo.Note.Error.nonpositive) { try Tempo.Note(-1) }
    }

    @Test
    func `bars are as long as their beats and compound beats divide in three`() throws {
        let common = try Tempo.Meter.signature(4, over: .quarter)
        let waltz = try Tempo.Meter.signature(3, over: .quarter)
        let jig = try Tempo.Meter.signature(6, over: .eighth)
        let five = try Tempo.Meter.signature(5, over: .eighth)
        #expect(common == .common)
        #expect(waltz == .triple)
        #expect(jig == (try Tempo.Meter(2, of: .quarter.dotted())))
        #expect([common, waltz, jig, five].map(\.beats) == [4, 3, 2, 5])
        #expect([common, waltz, jig, five].map(\.compound) == [false, false, true, false])
        #expect(common.wholes == 1)
        #expect(waltz.wholes == (try Rational(numerator: 3, denominator: 4)))
        #expect(jig.wholes == (try Rational(numerator: 3, denominator: 4)))
        #expect(five.wholes == (try Rational(numerator: 5, denominator: 8)))
        #expect(try Tempo.Meter.signature(3, over: .eighth).compound == false)
        #expect(throws: Tempo.Meter.Error.empty) { try Tempo.Meter.signature(0, over: .quarter) }
    }

    @Test
    func `a note lasts the same at a tempo in quarters and in dotted quarters`() throws {
        let jig = try Tempo.Meter.signature(6, over: .eighth)
        let dotted = Tempo.minute(80, meter: jig)
        let quarters = Tempo.minute(120, meter: jig, beat: .quarter)
        #expect(dotted.beat == .quarter.dotted())
        for note in [Tempo.Note.eighth, .quarter, .half.dotted()] {
            #expect(dotted.duration(of: note) == quarters.duration(of: note))
        }
        #expect(dotted.duration(of: .quarter) == (try Rational(numerator: 1, denominator: 2)))
        #expect(dotted.bar == quarters.bar)
        #expect(dotted.bar == dotted.instant(2))
    }
}
