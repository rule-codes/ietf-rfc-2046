extension IETF.RFC.`2046`.Boundary {

    public struct Received: Sendable, Hashable {

        public let rawValue: String

        public init(_ rawValue: String) {
            self.rawValue = rawValue
        }
    }
}
