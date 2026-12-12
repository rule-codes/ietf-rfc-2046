import Byte
import INCITS_4_1986

extension IETF.RFC.`2046` {

    public struct Boundary: Sendable {

        public let rawValue: String

        public init(
            __unchecked _: Void,
            rawValue: String
        ) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`2046`.Boundary {

    @inline(always)
    static func isValidBoundaryCharacter(_ code: ASCII.Code) -> Bool {
        code.isAlphanumeric
            || code == ASCII.Code.apostrophe
            || code == ASCII.Code.leftParenthesis
            || code == ASCII.Code.rightParenthesis
            || code == ASCII.Code.plusSign
            || code == ASCII.Code.underline
            || code == ASCII.Code.comma
            || code == ASCII.Code.hyphen
            || code == ASCII.Code.period
            || code == ASCII.Code.solidus
            || code == ASCII.Code.colon
            || code == ASCII.Code.equalsSign
            || code == ASCII.Code.questionMark
            || code == ASCII.Code.space
    }
}

extension IETF.RFC.`2046`.Boundary: Swift::RawRepresentable {

    public init?(rawValue: String) {
        do throws(IETF.RFC.`2046`.Boundary.Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2046`.Boundary: CustomStringConvertible {

    public var description: String { rawValue }
}

extension IETF.RFC.`2046`.Boundary {

    public init(_ string: some StringProtocol) throws(Error) {
        let value = String(string)
        let count = value.utf8.count

        guard count > 0 else {
            throw Error.empty
        }

        guard count <= Limits.maxLength else {
            throw Error.tooLong(count)
        }

        var lastCode: ASCII.Code = 0

        for byte in value.utf8 {
            let code: ASCII.Code
            do throws(ASCII.Code.Error) {
                code = try ASCII.Code(Byte(bitPattern: byte))
            } catch {
                throw Error.notASCII(value)
            }

            lastCode = code

            guard Self.isValidBoundaryCharacter(code) else {
                throw Error.invalidCharacter(
                    value,
                    code: code,
                    reason: "Only alphanumerics and '()+_,-./:=? are allowed"
                )
            }
        }

        if lastCode == ASCII.Code.space {
            throw Error.endsWithWhitespace(value)
        }

        self.init(__unchecked: (), rawValue: value)
    }
}

extension IETF.RFC.`2046`.Boundary: Hashable {

    public func hash(into hasher: inout Hasher) {
        hasher.combine(rawValue)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue == rhs.rawValue
    }

    public static func == (lhs: Self, rhs: String) -> Bool {
        lhs.rawValue == rhs
    }
}
