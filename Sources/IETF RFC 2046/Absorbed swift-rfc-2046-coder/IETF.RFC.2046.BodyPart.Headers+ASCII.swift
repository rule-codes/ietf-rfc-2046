#if Coder
    public import ASCII
    public import ASCII_Grammar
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
            var lines: [Byte] = []
            headers.write(into: &lines)
            buffer.append(contentsOf: lines.lazy.map { ASCII.Code(unchecked: $0) })
        }
    }

    extension IETF.RFC.`2046`.BodyPart.Headers: Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ headers: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            headers.write(into: &buffer)
        }
    }

    extension IETF.RFC.`2046`.BodyPart.Headers {

        private func write<Buffer: RangeReplaceableCollection<Byte>>(into buffer: inout Buffer) {
            var value: [Byte] = []
            let width = contentDisposition?.type == .formData ? Int.max : Self.foldingWidth

            if let contentDisposition {
                if width == .max {
                    Scan.append("Content-Disposition: ", into: &buffer)
                    IETF.RFC.`2183`.ContentDisposition.serialize(contentDisposition, into: &buffer)
                    Scan.append("\r\n", into: &buffer)
                } else {
                    IETF.RFC.`2183`.ContentDisposition.serialize(contentDisposition, into: &value)
                    Self.append("Content-Disposition", value, within: width, into: &buffer)
                }
            }

            if let contentType {
                if width == .max {
                    Scan.append("Content-Type: ", into: &buffer)
                    IETF.RFC.`2045`.ContentType.serialize(contentType, into: &buffer)
                    Scan.append("\r\n", into: &buffer)
                } else {
                    value.removeAll(keepingCapacity: true)
                    IETF.RFC.`2045`.ContentType.serialize(contentType, into: &value)
                    Self.append("Content-Type", value, within: width, into: &buffer)
                }
            }

            if let contentTransferEncoding {
                value.removeAll(keepingCapacity: true)
                IETF.RFC.`2045`.ContentTransferEncoding.serialize(contentTransferEncoding, into: &value)
                Self.append("Content-Transfer-Encoding", value, within: width, into: &buffer)
            }

            for header in custom {
                Scan.append(header.name.description, into: &buffer)
                Scan.append(": ", into: &buffer)
                Scan.append(header.value.description, into: &buffer)
                Scan.append("\r\n", into: &buffer)
            }
        }

        private static func append<Buffer: RangeReplaceableCollection<Byte>>(
            _ name: String,
            _ value: [Byte],
            within limit: Int,
            into buffer: inout Buffer
        ) {
            Scan.append(name, into: &buffer)
            Scan.append(": ", into: &buffer)
            var width = name.utf8.count + 2
            var start = value.startIndex
            while true {
                let end = segmentEnd(of: value, from: start)
                let segment = value[start..<end]
                if start != value.startIndex {
                    Scan.append(";", into: &buffer)
                    width += 1
                    if width + segment.count > limit {
                        Scan.append("\r\n", into: &buffer)
                        width = 0
                    }
                }
                buffer.append(contentsOf: segment)
                width += segment.count
                guard end != value.endIndex else { break }
                start = end + 1
            }
            Scan.append("\r\n", into: &buffer)
        }

        private static var foldingWidth: Int { 78 }

        private static func segmentEnd(of value: [Byte], from start: Int) -> Int {
            var quoted = false
            var escaped = false
            for index in start..<value.endIndex {
                if escaped {
                    escaped = false
                    continue
                }
                switch value[index].bitPattern {
                case 0x5C where quoted: escaped = true
                case 0x22: quoted.toggle()
                case 0x3B where !quoted && index + 1 < value.endIndex && value[index + 1] == ASCII.Code.space.byte: return index
                default: break
                }
            }
            return value.endIndex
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
