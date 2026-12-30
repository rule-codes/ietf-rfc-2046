#if Coder
    import ASCII
    public import Binary
    public import Byte
    import IETF_RFC_2045

    extension IETF.RFC.`2046`.BodyPart: Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ bodyPart: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {

            IETF.RFC.`2046`.BodyPart.Headers.serialize(bodyPart.headers, into: &buffer)

            Scan.append("\r\n", into: &buffer)

            buffer.append(
                contentsOf: IETF.RFC.`2046`.BodyPart.Content.encoding(
                    bodyPart.content.bytes,
                    transferEncoding: bodyPart.transferEncoding
                )
            )
        }
    }

    extension [Byte] {

        public init(_ bodyPart: IETF.RFC.`2046`.BodyPart) {
            self = []
            IETF.RFC.`2046`.BodyPart.serialize(bodyPart, into: &self)
        }
    }

    extension IETF.RFC.`2046`.BodyPart {

        public init<Bytes: Swift::Collection>(binary bytes: Bytes) throws(Error)
        where Bytes.Element == Byte {
            let bytes = [Byte](bytes)
            let (header, encoded) = Self.split(bytes)

            let headers: Headers
            do throws(Headers.Error) {
                headers = try Headers(lines: header)
            } catch {
                throw Error.invalidHeaders("\(error)")
            }

            guard let encoded else {
                self.init(headers: headers, content: Content([]))
                return
            }

            guard
                let decoded = Content.decoding(
                    [Byte](encoded),
                    transferEncoding: headers.contentTransferEncoding
                )
            else {
                throw Error.invalidTransferEncodedContent(IETF.RFC.`2046`.BodyPart.Content.invalid(headers.contentTransferEncoding))
            }

            self.init(headers: headers, content: Content(decoded))
        }

        private static func split(_ bytes: [Byte]) -> (header: ArraySlice<Byte>, content: ArraySlice<Byte>?) {
            split(bytes, at: "\r\n\r\n", first: ASCII.Code.cr.byte)
                ?? split(bytes, at: "\n\n", first: ASCII.Code.lf.byte)
                ?? (bytes[...], nil)
        }

        private static func split(
            _ bytes: [Byte],
            at blank: String,
            first: Byte
        ) -> (header: ArraySlice<Byte>, content: ArraySlice<Byte>?)? {
            for index in bytes.indices where bytes[index] == first {
                let rest = bytes[index...]
                if rest.lazy.map({ $0.bitPattern }).starts(with: blank.utf8) {
                    return (bytes[..<index], rest.dropFirst(blank.utf8.count))
                }
            }
            return nil
        }
    }
#endif
