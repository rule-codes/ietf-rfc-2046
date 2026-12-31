extension IETF.RFC.`2046`.Multipart.Subtype {

    public enum Error: Swift::Error, Equatable {

        case empty

        case notASCII(_ value: String)
    }
}

extension IETF.RFC.`2046`.Multipart.Subtype.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .empty:
            return "Multipart subtype cannot be empty"

        case .notASCII(let value):
            return "Multipart subtype '\(value)' contains a non-ASCII byte"
        }
    }
}

extension IETF.RFC.`2046`.Multipart.Subtype.Error: Swift.Hashable {}
