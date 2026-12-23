#if Coder
    import ASCII
    public import Byte
    import IETF_RFC_2045

    extension IETF.RFC.`2046`.Entity {

        public init<Bytes: Swift::Collection>(binary input: Bytes) where Bytes.Element == Byte {
            self.init(bytes: ArraySlice([Byte](input)), default: .textPlain, depth: 0)
        }

        static let depthLimit = 32

        init(bytes: ArraySlice<Byte>, default type: IETF.RFC.`2045`.ContentType, depth: Int) {
            let blank = Lines(bytes).first(where: \.isEmpty)?.startIndex ?? bytes.endIndex
            self.init(
                header: bytes[..<blank],
                content: bytes[Lines.next(after: blank, in: bytes)...],
                default: type,
                depth: depth
            )
        }

        init(
            header: ArraySlice<Byte>,
            content: ArraySlice<Byte>,
            default type: IETF.RFC.`2045`.ContentType,
            depth: Int
        ) {
            let fields = Self.fields(header).fields
            let contentType = Self.contentType(fields, default: type)
            self.init(
                fields: fields,
                contentType: contentType,
                body: Self.body(content, contentType: contentType, depth: depth)
            )
        }

        static func fields(
            _ header: ArraySlice<Byte>
        ) -> (fields: [IETF.RFC.`2046`.Entity.Field], malformed: ArraySlice<Byte>?) {
            var fields: [IETF.RFC.`2046`.Entity.Field] = []
            var malformed: ArraySlice<Byte>?
            var name: ArraySlice<Byte>?
            var value: ArraySlice<Byte> = []

            func finishField() {
                guard let name else { return }
                fields.append(
                    IETF.RFC.`2046`.Entity.Field(
                        name: String(decoding: trimmed(name), as: UTF8.self),
                        value: [Byte](trimmed(value))
                    )
                )
            }

            for line in Lines(header) {
                if name != nil, let first = line.first, isSpace(first) {
                    value.append(contentsOf: line)
                    continue
                }
                let separator = line.firstIndex(of: ASCII.Code.colon.byte)
                if malformed == nil, !isFieldName(line[..<(separator ?? line.startIndex)]) { malformed = line }
                if let separator {
                    finishField()
                    name = line[..<separator]
                    value = line[(separator + 1)...]
                }
            }
            finishField()
            return (fields, malformed)
        }

        static func isFieldName(_ name: ArraySlice<Byte>) -> Bool {
            !name.isEmpty
                && name.allSatisfy { (0x21...0x7E).contains($0.bitPattern) && $0 != ASCII.Code.colon.byte }
        }

        static func contentType(
            _ fields: [IETF.RFC.`2046`.Entity.Field],
            default type: IETF.RFC.`2045`.ContentType
        ) -> IETF.RFC.`2045`.ContentType {
            guard let value = fields.first(where: { $0.isNamed("content-type") })?.value else {
                return type
            }
            do throws(IETF.RFC.`2045`.ContentType.Error) {
                return try IETF.RFC.`2045`.ContentType(ascii: value)
            } catch {
                return recovered(value)
            }
        }

        private static func recovered(_ value: [Byte]) -> IETF.RFC.`2045`.ContentType {
            do throws(IETF.RFC.`2045`.ContentType.Error) {
                return try IETF.RFC.`2045`.ContentType(recovering: value)
            } catch {
                return .textPlain
            }
        }

        static func body(
            _ content: ArraySlice<Byte>,
            contentType: IETF.RFC.`2045`.ContentType,
            depth: Int
        ) -> IETF.RFC.`2046`.Entity.Body {
            guard depth < depthLimit else { return .discrete([Byte](content)) }
            switch (contentType.type.description, contentType.subtype.description, contentType.boundary) {
            case ("multipart", let subtype, let boundary?):
                let split = IETF.RFC.`2046`.Multipart.Split([Byte](content), boundary: boundary)
                let inner: IETF.RFC.`2045`.ContentType = subtype == "digest" ? message : .textPlain
                return .multipart(
                    IETF.RFC.`2046`.Entity.Body.Multipart(
                        subtype: Self.subtype(subtype),
                        preamble: [Byte](split.preamble),
                        parts: split.parts.map { part in
                            IETF.RFC.`2046`.Entity(
                                header: part.header,
                                content: part.content,
                                default: inner,
                                depth: depth + 1
                            )
                        },
                        epilogue: [Byte](split.epilogue)
                    )
                )

            case ("message", "rfc822", _):
                return .message(IETF.RFC.`2046`.Entity(bytes: content, default: .textPlain, depth: depth + 1))

            default:
                return .discrete([Byte](content))
            }
        }

        static let message: IETF.RFC.`2045`.ContentType = {
            do throws(IETF.RFC.`2045`.ContentType.Error) {
                return try IETF.RFC.`2045`.ContentType(type: "message", subtype: "rfc822")
            } catch {
                return .textPlain
            }
        }()

        static func subtype(_ name: String) -> IETF.RFC.`2046`.Multipart.Subtype {
            do throws(IETF.RFC.`2046`.Multipart.Subtype.Error) {
                return try IETF.RFC.`2046`.Multipart.Subtype(name)
            } catch {
                return .mixed
            }
        }

        static func isSpace(_ byte: Byte) -> Bool {
            byte == ASCII.Code.space.byte || byte == ASCII.Code.htab.byte
        }

        static func trimmed(_ bytes: ArraySlice<Byte>) -> ArraySlice<Byte> {
            let isWhitespace: (Byte) -> Bool = { isSpace($0) || $0 == ASCII.Code.cr.byte || $0 == ASCII.Code.lf.byte }
            let start = bytes.firstIndex { !isWhitespace($0) } ?? bytes.endIndex
            let end = bytes.lastIndex { !isWhitespace($0) }.map { $0 + 1 } ?? start
            return bytes[start..<end]
        }
    }
#endif
