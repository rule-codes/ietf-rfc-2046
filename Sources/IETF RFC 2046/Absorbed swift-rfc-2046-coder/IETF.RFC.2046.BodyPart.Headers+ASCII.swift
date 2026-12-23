#if Coder
    public import ASCII
    public import Binary
    public import Byte
    import IETF_RFC_2045
    import IETF_RFC_2183
    public import IETF_RFC_5322

    extension IETF.RFC.`2046`.BodyPart.Headers: ASCII.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ headers: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            buffer.append(contentsOf: headers.lines.lazy.map { ASCII.Code(unchecked: $0) })
        }
    }

    extension IETF.RFC.`2046`.BodyPart.Headers: Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ headers: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            buffer.append(contentsOf: headers.lines)
        }
    }

    extension IETF.RFC.`2046`.BodyPart.Headers {

        private var lines: [Byte] {
            var lines: [Byte] = []
            let width = contentDisposition?.type == .formData ? Int.max : Self.foldingWidth

            if let contentDisposition {
                var value: [Byte] = []
                IETF.RFC.`2183`.ContentDisposition.serialize(contentDisposition, into: &value)
                Self.append("Content-Disposition", value, within: width, into: &lines)
            }

            if let contentType {
                var value: [Byte] = []
                IETF.RFC.`2045`.ContentType.serialize(contentType, into: &value)
                Self.append("Content-Type", value, within: width, into: &lines)
            }

            if let contentTransferEncoding {
                var value: [Byte] = []
                IETF.RFC.`2045`.ContentTransferEncoding.serialize(contentTransferEncoding, into: &value)
                Self.append("Content-Transfer-Encoding", value, within: width, into: &lines)
            }

            for header in custom {
                Scan.append(header.name.description, into: &lines)
                Scan.append(": ", into: &lines)
                Scan.append(header.value.description, into: &lines)
                Scan.append("\r\n", into: &lines)
            }

            return lines
        }

        private static func append(_ name: String, _ value: [Byte], within limit: Int, into lines: inout [Byte]) {
            Scan.append(name, into: &lines)
            Scan.append(": ", into: &lines)
            var width = name.utf8.count + 2
            for (index, segment) in segments(value).enumerated() {
                if index > 0 {
                    Scan.append(";", into: &lines)
                    width += 1
                    if width + segment.count > limit {
                        Scan.append("\r\n", into: &lines)
                        width = 0
                    }
                }
                lines.append(contentsOf: segment)
                width += segment.count
            }
            Scan.append("\r\n", into: &lines)
        }

        private static var foldingWidth: Int { 78 }

        private static func segments(_ value: [Byte]) -> [ArraySlice<Byte>] {
            var segments: [ArraySlice<Byte>] = []
            var start = value.startIndex
            var quoted = false
            var escaped = false
            for index in value.indices {
                if escaped {
                    escaped = false
                    continue
                }
                switch value[index].bitPattern {
                case 0x5C where quoted: escaped = true
                case 0x22: quoted.toggle()

                case 0x3B where !quoted && value.dropFirst(index + 1).first == ASCII.Code.space.byte:
                    segments.append(value[start..<index])
                    start = index + 1

                default: break
                }
            }
            segments.append(value[start...])
            return segments
        }
    }

    extension IETF.RFC.`2046`.BodyPart.Headers: ASCII.Parseable {

        public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
        where Bytes.Element == Byte {
            try self.init(lines: ArraySlice([Byte](bytes)))
        }

        init(lines bytes: ArraySlice<Byte>) throws(Error) {
            self.init()

            let space = ASCII.Code.space.byte
            let htab = ASCII.Code.htab.byte
            var logicalLine: ArraySlice<Byte> = []
            for line in Lines(bytes) where !line.isEmpty {
                if !logicalLine.isEmpty, line.first == space || line.first == htab {
                    logicalLine.append(contentsOf: line)
                } else {
                    try self.read(logicalLine)
                    logicalLine = line
                }
            }
            try self.read(logicalLine)
        }

        private mutating func read(_ line: ArraySlice<Byte>) throws(Error) {
            guard !line.isEmpty else { return }

            let header: IETF.RFC.`5322`.Header
            do throws(IETF.RFC.`5322`.Header.Error) {
                header = try IETF.RFC.`5322`.Header(ascii: line)
            } catch {
                throw Error.invalidHeaderLine(String(decoding: line, as: UTF8.self))
            }

            let valueBytes = header.value.description.utf8.lazy.map(Byte.init(bitPattern:))

            switch header.name {
            case .contentDisposition:
                do throws(IETF.RFC.`2183`.ContentDisposition.Error) {
                    contentDisposition = try IETF.RFC.`2183`.ContentDisposition(ascii: valueBytes)
                } catch {
                    contentDisposition = nil
                }

            case .contentType:
                do throws(IETF.RFC.`2045`.ContentType.Error) {
                    contentType = try IETF.RFC.`2045`.ContentType(ascii: valueBytes)
                } catch {
                    contentType = nil
                }

            case .contentTransferEncoding:
                do throws(IETF.RFC.`2045`.ContentTransferEncoding.Error) {
                    contentTransferEncoding = try IETF.RFC.`2045`.ContentTransferEncoding(ascii: valueBytes)
                } catch {
                    contentTransferEncoding = nil
                }

            default:
                custom.append(header)
            }
        }
    }

    extension [Byte] {

        public init(_ headers: IETF.RFC.`2046`.BodyPart.Headers) {
            self = []
            IETF.RFC.`2046`.BodyPart.Headers.serialize(headers, into: &self)
        }
    }

    extension IETF.RFC.`2046`.BodyPart.Headers: CustomStringConvertible {

        public var description: String {
            String(decoding: [Byte](self), as: UTF8.self)
        }
    }

    extension IETF.RFC.`2046`.BodyPart.Headers {

        public subscript(_ headerName: IETF.RFC.`5322`.Header.Name) -> String? {
            get {
                switch headerName {
                case .contentDisposition:
                    return contentDisposition.map { value in
                        var bytes: [Byte] = []
                        IETF.RFC.`2183`.ContentDisposition.serialize(value, into: &bytes)
                        return String(decoding: bytes, as: UTF8.self)
                    }

                case .contentType:
                    return contentType.map { value in
                        var bytes: [Byte] = []
                        IETF.RFC.`2045`.ContentType.serialize(value, into: &bytes)
                        return String(decoding: bytes, as: UTF8.self)
                    }

                case .contentTransferEncoding:
                    return contentTransferEncoding.map { value in
                        var bytes: [Byte] = []
                        IETF.RFC.`2045`.ContentTransferEncoding.serialize(value, into: &bytes)
                        return String(decoding: bytes, as: UTF8.self)
                    }

                default:
                    return custom[headerName]?.description
                }
            }
            set {
                switch headerName {
                case .contentDisposition:
                    contentDisposition = newValue.flatMap { value in
                        do throws(IETF.RFC.`2183`.ContentDisposition.Error) {
                            return try IETF.RFC.`2183`.ContentDisposition(ascii: [Byte](utf8: value))
                        } catch {
                            return nil
                        }
                    }

                case .contentType:
                    contentType = newValue.flatMap { value in
                        do throws(IETF.RFC.`2045`.ContentType.Error) {
                            return try IETF.RFC.`2045`.ContentType(ascii: [Byte](utf8: value))
                        } catch {
                            return nil
                        }
                    }

                case .contentTransferEncoding:
                    contentTransferEncoding = newValue.flatMap { value in
                        do throws(IETF.RFC.`2045`.ContentTransferEncoding.Error) {
                            return try IETF.RFC.`2045`.ContentTransferEncoding(ascii: [Byte](utf8: value))
                        } catch {
                            return nil
                        }
                    }

                default:
                    custom[headerName] = newValue.flatMap { IETF.RFC.`5322`.Header.Value(rawValue: $0) }
                }
            }
        }
    }
#endif
