extension Tempo.Meter {
    public enum Error: Swift.Error, Hashable, Sendable {
        /// A bar of no beats.
        case empty
    }
}
