# tempo

Use this package when things happen on beats and you must say exactly when: a film cut to music, a score laid on its bars.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/tempo", branch: "main")`
- `.product(name: "Tempo", package: "tempo")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Tempo` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Tempo

- `Tempo` (struct)
- `Tempo.Meter` (struct)
- `Tempo.Meter.Error` (enum)
- `Tempo.Note` (struct)
- `Tempo.Note.Error` (enum)
