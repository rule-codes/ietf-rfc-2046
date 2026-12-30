#if Coder
    import ASCII
    public import Binary
    public import Byte
    import IETF_RFC_2045

    extension IETF.RFC.`2046`.BodyPart.Content: Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ content: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            buffer.append(contentsOf: content.rawValue)
        }
    }

    extension [Byte] {

        public init(_ content: IETF.RFC.`2046`.BodyPart.Content) {
            self = content.rawValue
        }
    }

    extension IETF.RFC.`2046`.BodyPart.Content {

        static func decoding(
            _ bytes: [Byte],
            transferEncoding: IETF.RFC.`2045`.ContentTransferEncoding?
        ) -> [Byte]? {
            switch transferEncoding {
            case .base64:
                return IETF.RFC.`2045`.Base64.decode(bytes)

            case .quotedPrintable:
                return IETF.RFC.`2046`.QuotedPrintable.decode(bytes)

            default:
                return bytes
            }
        }

        static func invalid(_ transferEncoding: IETF.RFC.`2045`.ContentTransferEncoding?) -> String {
            var name = "raw"
            if let transferEncoding { name = String(decoding: [Byte](transferEncoding), as: UTF8.self) }
            return "content is not valid \(name)"
        }

        static func encoding(
            _ bytes: [Byte],
            transferEncoding: IETF.RFC.`2045`.ContentTransferEncoding?
        ) -> [Byte] {
            switch transferEncoding {
            case .base64:
                return IETF.RFC.`2045`.Base64.encode(bytes).map { $0.byte }

            case .quotedPrintable:
                return IETF.RFC.`2046`.QuotedPrintable.encode(bytes)

            default:
                return bytes
            }
        }
    }
#endif
