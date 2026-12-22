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
            let (fields, content) = Self.split(bytes)
            let contentType = Self.contentType(fields, default: type)
            self.init(
                fields: fields,
                contentType: contentType,
                body: Self.body(content, contentType: contentType, depth: depth)
            )
        }

        static func split(_ bytes: ArraySlice<Byte>) -> (fields: [IETF.RFC.`2046`.Entity.Field], content: ArraySlice<Byte>) {
            var fields: [IETF.RFC.`2046`.Entity.Field] = []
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

            for line in Lines(bytes) {
                guard let first = line.first else {
                    finishField()
                    return (fields, bytes[Lines.next(after: line.endIndex, in: bytes)...])
                }
                if name != nil, isSpace(first) {
                    value.append(contentsOf: line)
                } else if let separator = line.firstIndex(of: ASCII.Code.colon.byte) {
                    finishField()
                    name = line[..<separator]
                    value = line[(separator + 1)...]
                }
            }
            finishField()
            return (fields, [])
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
                let regions = IETF.RFC.`2046`.Multipart.regions(content, boundary: boundary)
                let inner: IETF.RFC.`2045`.ContentType = subtype == "digest" ? message : .textPlain
                return .multipart(
                    IETF.RFC.`2046`.Entity.Body.Multipart(
                        subtype: Self.subtype(subtype),
                        preamble: [Byte](regions.preamble ?? []),
                        parts: regions.parts.map { IETF.RFC.`2046`.Entity(bytes: $0, default: inner, depth: depth + 1) },
                        epilogue: [Byte](regions.epilogue ?? [])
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
