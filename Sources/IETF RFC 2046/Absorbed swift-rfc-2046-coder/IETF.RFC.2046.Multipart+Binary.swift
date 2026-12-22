#if Coder
    import ASCII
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
                Scan.append("\r\n\r\n", into: &buffer)
            }

            for part in multipart.parts {
                Scan.append("--", into: &buffer)
                IETF.RFC.`2046`.Boundary.serialize(multipart.boundary, into: &buffer)
                Scan.append("\r\n", into: &buffer)

                IETF.RFC.`2046`.BodyPart.serialize(part, into: &buffer)
                Scan.append("\r\n", into: &buffer)
            }

            Scan.append("--", into: &buffer)
            IETF.RFC.`2046`.Boundary.serialize(multipart.boundary, into: &buffer)
            Scan.append("--\r\n", into: &buffer)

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
            reserveCapacity(
                (multipart.preamble.map { $0.utf8.count + 4 } ?? 0)
                    + multipart.parts.reduce(delimiterCount) { $0 + delimiterCount + 2 + $1.content.bytes.count }
                    + (multipart.epilogue.map { $0.utf8.count + 2 } ?? 0)
            )
            IETF.RFC.`2046`.Multipart.serialize(multipart, into: &self)
        }
    }

    extension IETF.RFC.`2046`.Multipart {

        enum Delimiter {
            case interior
            case final
        }

        static func delimiter(_ line: ArraySlice<Byte>, boundary: String) -> Delimiter? {
            let hyphen = ASCII.Code.hyphen.byte
            var rest = line
            guard rest.popFirst() == hyphen, rest.popFirst() == hyphen else { return nil }
            for unit in boundary.utf8 {
                guard rest.popFirst()?.bitPattern == unit else { return nil }
            }
            if Self.isPadding(rest) { return .interior }
            guard rest.popFirst() == hyphen, rest.popFirst() == hyphen else { return nil }
            return Self.isPadding(rest) ? .final : nil
        }

        private static func isPadding(_ bytes: ArraySlice<Byte>) -> Bool {
            bytes.allSatisfy { $0 == ASCII.Code.space.byte || $0 == ASCII.Code.htab.byte }
        }

        static func bodyPart(fromRegion region: ArraySlice<Byte>) throws(Error) -> IETF.RFC.`2046`.BodyPart {
            let blank = Lines(region).first(where: \.isEmpty)
            let headerEnd = blank?.startIndex ?? region.endIndex
            let contentStart = Lines.next(after: headerEnd, in: region)

            let headers: IETF.RFC.`2046`.BodyPart.Headers
            do throws(IETF.RFC.`2046`.BodyPart.Headers.Error) {
                headers = try IETF.RFC.`2046`.BodyPart.Headers(
                    lines: region[..<headerEnd]
                )
            } catch {
                throw Error.invalidBodyPart("Headers: \(error)")
            }

            let contentBytes = [Byte](region[contentStart...])

            guard
                let decoded = IETF.RFC.`2046`.BodyPart.Content.decoding(
                    contentBytes,
                    transferEncoding: headers.contentTransferEncoding
                )
            else {
                throw Error.invalidBodyPart(
                    "content is not valid \(headers.contentTransferEncoding.map { String(decoding: [Byte]($0), as: UTF8.self) } ?? "raw")"
                )
            }
            return IETF.RFC.`2046`.BodyPart(headers: headers, content: IETF.RFC.`2046`.BodyPart.Content(decoded))
        }
    }

    extension IETF.RFC.`2046`.Multipart {

        public init<Bytes: Swift::Collection>(
            binary input: Bytes,
            boundary: IETF.RFC.`2046`.Boundary,
            subtype: IETF.RFC.`2046`.Multipart.Subtype = .mixed
        ) throws(Error) where Bytes.Element == Byte {
            let regions = Self.regions([Byte](input)[...], boundary: boundary.description)
            var parts: [IETF.RFC.`2046`.BodyPart] = []
            parts.reserveCapacity(regions.parts.count)
            for region in regions.parts {
                parts.append(try Self.bodyPart(fromRegion: region))
            }
            try self.init(
                subtype: subtype,
                parts: parts,
                boundary: boundary,
                preamble: regions.preamble.map { String(decoding: $0, as: UTF8.self) },
                epilogue: regions.epilogue.map { String(decoding: $0, as: UTF8.self) }
            )
        }

        static func regions(
            _ bytes: ArraySlice<Byte>,
            boundary: String
        ) -> (preamble: ArraySlice<Byte>?, parts: [ArraySlice<Byte>], epilogue: ArraySlice<Byte>?) {
            var parts: [ArraySlice<Byte>] = []
            var preamble: ArraySlice<Byte>?

            var regionStart = bytes.startIndex
            var previousContentEnd = bytes.startIndex
            var sawFirstDelimiter = false

            for line in Lines(bytes) {
                guard let delimiter = Self.delimiter(line, boundary: boundary) else {
                    previousContentEnd = line.endIndex
                    continue
                }

                let region = bytes[regionStart..<previousContentEnd]
                if sawFirstDelimiter {
                    parts.append(region)
                } else {
                    preamble = region.isEmpty ? nil : region
                    sawFirstDelimiter = true
                }

                let next = Lines.next(after: line.endIndex, in: bytes)
                if delimiter == .final {
                    return (preamble, parts, Self.epilogue(bytes[next...]))
                }
                regionStart = next
                previousContentEnd = next
            }

            if sawFirstDelimiter {
                parts.append(bytes[regionStart..<previousContentEnd])
            }
            return (preamble, parts, nil)
        }

        private static func epilogue(_ bytes: ArraySlice<Byte>) -> ArraySlice<Byte>? {
            var region = bytes
            if region.last == ASCII.Code.lf.byte { region.removeLast() }
            if region.last == ASCII.Code.cr.byte { region.removeLast() }
            return region.isEmpty ? nil : region
        }
    }
#endif
