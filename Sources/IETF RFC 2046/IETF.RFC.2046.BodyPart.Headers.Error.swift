extension IETF.RFC.`2046`.BodyPart.Headers {

    public enum Error: Swift::Error, Equatable {

        case invalidHeaderLine(_ line: String)

        case emptyHeaderName
    }
}

extension IETF.RFC.`2046`.BodyPart.Headers.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .invalidHeaderLine(let line):
            return "Invalid header line (missing ':'): '\(line)'"

        case .emptyHeaderName:
            return "Header name cannot be empty"
        }
    }
}

extension IETF.RFC.`2046`.BodyPart.Headers.Error: Swift.Hashable {}
