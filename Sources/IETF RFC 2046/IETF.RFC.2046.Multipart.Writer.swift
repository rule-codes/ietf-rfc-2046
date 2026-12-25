#if Coder
    import ASCII
    public import Byte

    extension IETF.RFC.`2046`.Multipart {

        public struct Writer: Sendable, Hashable {
            private let boundary: IETF.RFC.`2046`.Boundary
            private var place = Place.between

            public init(boundary: IETF.RFC.`2046`.Boundary) {
                self.boundary = boundary
            }
        }
    }

    extension IETF.RFC.`2046`.Multipart.Writer {
        private enum Place {
            case between
            case part
            case closed
        }

        public var isClosed: Bool { place == .closed }

        public mutating func write<Buffer: RangeReplaceableCollection<Byte>>(
            _ event: IETF.RFC.`2046`.Multipart.Event,
            into buffer: inout Buffer
        ) throws(Error) {
            switch (event, place) {
            case (.fields(let fields), .between):
                if let malformed = fields.first(where: { !Self.isWritable($0) }) {
                    throw .malformedField(malformed.name)
                }
                IETF.RFC.`2046`.Multipart.open(boundary, into: &buffer)
                for field in fields {
                    Scan.append(field.name + ": ", into: &buffer)
                    buffer.append(contentsOf: field.value)
                    Scan.append("\r\n", into: &buffer)
                }
                Scan.append("\r\n", into: &buffer)
                place = .part

            case (.content(let bytes), .part):
                buffer.append(contentsOf: bytes)

            case (.partEnd, .part):
                Scan.append("\r\n", into: &buffer)
                place = .between

            case (.end, .between):
                IETF.RFC.`2046`.Multipart.close(boundary, into: &buffer)
                place = .closed

            default: throw .misplaced
            }
        }

        private static func isWritable(_ field: IETF.RFC.`2046`.Entity.Field) -> Bool {
            IETF.RFC.`2046`.Entity.isFieldName(ArraySlice([Byte](utf8: field.name)))
                && !field.value.contains { $0 == ASCII.Code.cr.byte || $0 == ASCII.Code.lf.byte }
        }
    }
#endif
