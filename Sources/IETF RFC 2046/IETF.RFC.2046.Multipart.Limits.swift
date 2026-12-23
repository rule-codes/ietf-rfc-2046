extension IETF.RFC.`2046`.Multipart {

    // UNFROZEN: a set of limits that grows with each resource a reader bounds.
    public struct Limits: Hashable, Sendable {

        public let header: UInt

        public let parts: UInt

        public init(header: UInt = 16 * 1024, parts: UInt = 1024) {
            self.header = header
            self.parts = parts
        }
    }
}

extension IETF.RFC.`2046`.Multipart.Limits {

    static let none = Self(header: .max, parts: .max)
}
