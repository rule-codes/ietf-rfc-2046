public import Byte
public import IETF_RFC_2045

extension IETF.RFC.`2046`.BodyPart {

    public struct Content: Hashable, Sendable {

        public let rawValue: [Byte]

        public init(_ bytes: [Byte]) {
            self.rawValue = bytes
        }
    }
}

extension IETF.RFC.`2046`.BodyPart.Content {

    public init<Bytes: Swift::Collection>(binary bytes: Bytes) where Bytes.Element == Byte {
        self.init([Byte](bytes))
    }

    public init(_ string: some StringProtocol) {
        self.init(string.utf8.map(Byte.init(bitPattern:)))
    }
}

extension IETF.RFC.`2046`.BodyPart.Content {

    public init(text bytes: some Swift::Sequence<Byte>) {
        self.init(canonicalizing: [Byte](bytes))
    }

    init<Bytes: Swift::Collection<Byte>>(canonicalizing bytes: Bytes) {
        var count = 0
        Self.canonical(bytes) { _ in count += 1 }
        var canonical: [Byte] = []
        canonical.reserveCapacity(count)
        Self.canonical(bytes) { canonical.append($0) }
        self.init(canonical)
    }

    private static func canonical<Bytes: Swift::Collection<Byte>>(_ bytes: Bytes, _ body: (Byte) -> Void) {
        var previous: UInt8 = 0
        for byte in bytes {
            switch byte.bitPattern {
            case 0x0A where previous == 0x0D: break

            case 0x0A, 0x0D:
                body(Byte(bitPattern: 0x0D))
                body(Byte(bitPattern: 0x0A))

            default: body(byte)
            }
            previous = byte.bitPattern
        }
    }

    public var textTransferEncoding: IETF.RFC.`2045`.ContentTransferEncoding {
        var length = 0
        var isSevenBit = true
        for byte in rawValue {
            if byte.bitPattern == 0x0D || byte.bitPattern == 0x0A {
                length = 0
                continue
            }
            length += 1
            guard length <= Self.lineLimit else { return .quotedPrintable }
            if byte.bitPattern >= 0x80 { isSevenBit = false }
        }
        return isSevenBit ? .sevenBit : .eightBit
    }

    public static var lineLimit: Int { 998 }
}

extension IETF.RFC.`2046`.BodyPart.Content {

    var bytes: [Byte] {
        rawValue
    }
}

extension IETF.RFC.`2046`.BodyPart.Content: Swift::RawRepresentable {

    public init?(rawValue: [Byte]) {
        self.init(rawValue)
    }
}

extension IETF.RFC.`2046`.BodyPart.Content: CustomStringConvertible {

    public var description: String {
        String(decoding: rawValue, as: UTF8.self)
    }
}
