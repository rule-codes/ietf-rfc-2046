#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
    public import Byte

    extension IETF.RFC.`2046`.Boundary: ASCII.Parseable {

        public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
        where Bytes.Element == Byte {
            let text = String(decoding: bytes, as: UTF8.self)
            guard text.utf8.allSatisfy({ $0 < 0x80 }) else {
                throw Error.notASCII(text)
            }
            try self.init(text)
        }
    }

    extension IETF.RFC.`2046`.Boundary: ASCII.Serializable,
        Binary.Serializable
    {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ boundary: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            Scan.append(boundary.rawValue, into: &buffer)
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ boundary: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            Scan.append(boundary.rawValue, into: &buffer)
        }
    }

    extension [Byte] {

        public init(_ boundary: IETF.RFC.`2046`.Boundary) {
            self = []
            IETF.RFC.`2046`.Boundary.serialize(boundary, into: &self)
        }
    }
#endif
