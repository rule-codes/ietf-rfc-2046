#if Coder
    public import Binary
    public import Byte
    import IETF_RFC_2045

    extension IETF.RFC.`2046`.Multipart: Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ multipart: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            if let preamble = multipart.preamble {
                Scan.append(preamble, into: &buffer)
                Scan.append("\r\n", into: &buffer)
            }

            for part in multipart.parts {
                Self.write(
                    part.headers,
                    content: IETF.RFC.`2046`.BodyPart.Content.encoding(part.content.bytes, transferEncoding: part.transferEncoding),
                    boundary: multipart.boundary,
                    into: &buffer
                )
            }

            Self.close(multipart.boundary, into: &buffer)

            if let epilogue = multipart.epilogue {
                Scan.append(epilogue, into: &buffer)
                Scan.append("\r\n", into: &buffer)
            }
        }
    }

    extension [Byte] {

        public init(_ multipart: IETF.RFC.`2046`.Multipart) {
            self = []
            let delimiterCount = multipart.boundary.description.utf8.count + 6
            let textCount = (multipart.preamble ?? "").utf8.count + (multipart.epilogue ?? "").utf8.count + 4
            reserveCapacity(
                multipart.parts.reduce(textCount + delimiterCount) {
                    Swift::min($0, Int.max / 4) + delimiterCount + 2 + $1.content.bytes.count
                }
            )
            IETF.RFC.`2046`.Multipart.serialize(multipart, into: &self)
        }
    }

    extension IETF.RFC.`2046`.Multipart {

        public static func write<Buffer: RangeReplaceableCollection<Byte>, Content: Swift::Sequence<Byte>>(
            _ headers: IETF.RFC.`2046`.BodyPart.Headers,
            content: Content,
            boundary: IETF.RFC.`2046`.Boundary,
            into buffer: inout Buffer
        ) {
            open(boundary, into: &buffer)
            IETF.RFC.`2046`.BodyPart.Headers.serialize(headers, into: &buffer)
            Scan.append("\r\n", into: &buffer)
            buffer.append(contentsOf: content)
            Scan.append("\r\n", into: &buffer)
        }

        static func open<Buffer: RangeReplaceableCollection<Byte>>(
            _ boundary: IETF.RFC.`2046`.Boundary,
            into buffer: inout Buffer
        ) {
            Scan.append("--", into: &buffer)
            IETF.RFC.`2046`.Boundary.serialize(boundary, into: &buffer)
            Scan.append("\r\n", into: &buffer)
        }

        public static func close<Buffer: RangeReplaceableCollection<Byte>>(
            _ boundary: IETF.RFC.`2046`.Boundary,
            into buffer: inout Buffer
        ) {
            Scan.append("--", into: &buffer)
            IETF.RFC.`2046`.Boundary.serialize(boundary, into: &buffer)
            Scan.append("--\r\n", into: &buffer)
        }
    }

    extension IETF.RFC.`2046`.Multipart {

        public init<Bytes: Swift::Collection>(
            binary input: Bytes,
            boundary: IETF.RFC.`2046`.Boundary,
            subtype: IETF.RFC.`2046`.Multipart.Subtype = .mixed
        ) throws(Error) where Bytes.Element == Byte {
            let split = Split([Byte](input), boundary: boundary.description)
            guard split.isClosed || split.parts.isEmpty else { throw .invalidFormat("no closing boundary") }
            var parts: [IETF.RFC.`2046`.BodyPart] = []
            parts.reserveCapacity(split.parts.count)
            for part in split.parts {
                parts.append(try Self.bodyPart(part))
            }
            try self.init(
                subtype: subtype,
                parts: parts,
                boundary: boundary,
                preamble: split.preamble.isEmpty ? nil : String(decoding: split.preamble, as: UTF8.self),
                epilogue: split.epilogue.isEmpty ? nil : String(decoding: split.epilogue, as: UTF8.self)
            )
        }

        private static func bodyPart(_ part: Split.Part) throws(Error) -> IETF.RFC.`2046`.BodyPart {
            let headers: IETF.RFC.`2046`.BodyPart.Headers
            do throws(IETF.RFC.`2046`.BodyPart.Headers.Error) {
                headers = try IETF.RFC.`2046`.BodyPart.Headers(lines: part.header)
            } catch {
                throw Error.invalidBodyPart("Headers: \(error)")
            }
            guard
                let decoded = IETF.RFC.`2046`.BodyPart.Content.decoding(
                    [Byte](part.content),
                    transferEncoding: headers.contentTransferEncoding
                )
            else {
                throw Error.invalidBodyPart(IETF.RFC.`2046`.BodyPart.Content.invalid(headers.contentTransferEncoding))
            }
            return IETF.RFC.`2046`.BodyPart(headers: headers, content: IETF.RFC.`2046`.BodyPart.Content(decoded))
        }
    }
#endif
