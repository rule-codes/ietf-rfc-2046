import IETF_RFC_2045

extension IETF.RFC.`2046`.Multipart {

    public struct Subtype: Sendable {

        public let rawValue: String

        init(
            __unchecked _: Void,
            rawValue: String
        ) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`2046`.Multipart.Subtype: Swift::RawRepresentable {

    public init?(rawValue: String) {
        do throws(IETF.RFC.`2046`.Multipart.Subtype.Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2046`.Multipart.Subtype: CustomStringConvertible {

    public var description: String { rawValue }
}

extension IETF.RFC.`2046`.Multipart.Subtype {

    public init(_ string: some StringProtocol) throws(Error) {
        guard !string.isEmpty else {
            throw Error.empty
        }

        let value = String(string)
        guard value.utf8.allSatisfy({ $0 < 0x80 }) else {
            throw Error.notASCII(value)
        }

        self.init(__unchecked: (), rawValue: value.lowercased())
    }

    init(_ name: IETF.RFC.`6838`.MediaType.Name) {
        self.init(__unchecked: (), rawValue: name.description)
    }
}

extension IETF.RFC.`2046`.Multipart.Subtype: Hashable {

    public static func == (lhs: Self, rhs: String) -> Bool {
        lhs.rawValue == rhs.lowercased()
    }
}

extension IETF.RFC.`2046`.Multipart.Subtype {

    public static let mixed = Self(__unchecked: (), rawValue: "mixed")

    public static let alternative = Self(__unchecked: (), rawValue: "alternative")

    public static let digest = Self(__unchecked: (), rawValue: "digest")

    public static let parallel = Self(__unchecked: (), rawValue: "parallel")
}

extension IETF.RFC.`2046`.Multipart.Subtype {

    public static let related = Self(__unchecked: (), rawValue: "related")

    public static let formData = Self(__unchecked: (), rawValue: "form-data")

    public static let byteranges = Self(__unchecked: (), rawValue: "byteranges")

    public static let signed = Self(__unchecked: (), rawValue: "signed")

    public static let encrypted = Self(__unchecked: (), rawValue: "encrypted")

    public static let report = Self(__unchecked: (), rawValue: "report")
}
