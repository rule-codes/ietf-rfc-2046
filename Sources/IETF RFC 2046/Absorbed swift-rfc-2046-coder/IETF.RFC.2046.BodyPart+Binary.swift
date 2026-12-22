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
            let separator = Self.separator(in: bytes)

            let headers: Headers
            do throws(Headers.Error) {
                headers = try Headers(lines: bytes[..<(separator?.lowerBound ?? bytes.endIndex)])
            } catch {
                throw Error.invalidHeaders("\(error)")
            }

            guard let separator else {
                self.init(headers: headers, content: Content([]))
                return
            }

            let contentBytes = [Byte](bytes[separator.upperBound...])

            guard
                let decoded = Content.decoding(
                    contentBytes,
                    transferEncoding: headers.contentTransferEncoding
                )
            else {
                throw Error.invalidTransferEncodedContent(
                    "content is not valid \(headers.contentTransferEncoding.map { String(decoding: [Byte]($0), as: UTF8.self) } ?? "raw")"
                )
            }

            self.init(headers: headers, content: Content(decoded))
        }

        private static func separator(in bytes: [Byte]) -> Range<Int>? {
            let cr = ASCII.Code.cr.byte
            let lf = ASCII.Code.lf.byte
            let crlfs = bytes.indices.dropLast(3).first { index in
                bytes[index] == cr && bytes[index + 1] == lf && bytes[index + 2] == cr && bytes[index + 3] == lf
            }
            if let crlfs { return crlfs..<(crlfs + 4) }
            let lfs = bytes.indices.dropLast().first { bytes[$0] == lf && bytes[$0 + 1] == lf }
            return lfs.map { $0..<($0 + 2) }
        }
    }
#endif
