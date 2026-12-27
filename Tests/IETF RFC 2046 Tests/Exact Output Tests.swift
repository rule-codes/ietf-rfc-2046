#if Coder
    import Byte
    import IETF_RFC_2045
    import IETF_RFC_2046
    import IETF_RFC_2183
    import IETF_RFC_5322
    import Testing

    @Suite
    struct `Exact Output Tests` {
        typealias Headers = IETF.RFC.`2046`.BodyPart.Headers
        typealias QuotedPrintable = IETF.RFC.`2046`.QuotedPrintable

        static func attachment(_ values: [String]) throws -> String {
            var parameters: [IETF.RFC.`2183`.ParameterName: IETF.RFC.`2183`.ParameterValue] = [:]
            for (index, value) in values.enumerated() { parameters[try .init("x-\(index)")] = try .init(value) }
            return Headers(
                contentDisposition: .init(type: .attachment, parameters: .init(extensionParameters: parameters))
            ).description
        }

        static func text(_ bytes: [Byte]?) -> String? {
            bytes.map { String(decoding: $0.map(\.bitPattern), as: UTF8.self) }
        }
    }

    extension `Exact Output Tests` {

        @Test
        func `a parameter that ends at the 78th character stays on its line`() throws {
            let fits = String(repeating: "a", count: 39)
            #expect(try Self.attachment([fits]) == "Content-Disposition: attachment; x-0=\"\(fits)\"\r\n")
            #expect("Content-Disposition: attachment; x-0=\"\(fits)\"".count == 78)
            #expect(try Self.attachment([fits + "a"]) == "Content-Disposition: attachment;\r\n x-0=\"\(fits)a\"\r\n")
        }

        @Test
        func `the width of a folded line counts from the fold`() throws {
            let first = String(repeating: "a", count: 41)
            let fits = String(repeating: "b", count: 22)
            #expect(" x-0=\"\(first)\"; x-1=\"\(fits)\"".count == 78)
            #expect(
                try Self.attachment([first, fits])
                    == "Content-Disposition: attachment;\r\n x-0=\"\(first)\"; x-1=\"\(fits)\"\r\n"
            )
            #expect(
                try Self.attachment([first, fits + "b"])
                    == "Content-Disposition: attachment;\r\n x-0=\"\(first)\";\r\n x-1=\"\(fits)b\"\r\n"
            )
        }

        @Test
        func `a parameter longer than a line has a line of its own`() throws {
            let long = String(repeating: "a", count: 100)
            #expect(
                try Self.attachment([long, "b", "c"])
                    == "Content-Disposition: attachment;\r\n x-0=\"\(long)\";\r\n x-1=\"b\"; x-2=\"c\"\r\n"
            )
        }

        @Test
        func `a semicolon in a quoted value is no place to fold`() throws {
            let rest = String(repeating: "; ", count: 20)
            #expect(
                try Self.attachment(["\\\"; " + rest, "b"])
                    == "Content-Disposition: attachment;\r\n x-0=\"\\\\\\\"; \(rest)\"; x-1=\"b\"\r\n"
            )
        }

        @Test
        func `the headers of form data stand on one line each`() throws {
            let name = String(repeating: "a", count: 80)
            let headers = Headers(
                contentDisposition: .init(
                    type: .formData,
                    parameters: .init(extensionParameters: [try .init("x-0"): try .init(name)])
                ),
                contentType: .textPlain,
                contentTransferEncoding: .base64
            )
            #expect(
                headers.description
                    == "Content-Disposition: form-data; x-0=\"\(name)\"\r\n"
                    + "Content-Type: \(try #require(headers[.contentType]))\r\nContent-Transfer-Encoding: base64\r\n"
            )
        }
    }

    extension `Exact Output Tests` {

        @Test
        func `quoted-printable breaks a line before its 76th character`() {
            let literal = String(repeating: "a", count: 75)
            #expect(Self.text(QuotedPrintable.encode([Byte](utf8: literal))) == literal)
            #expect(Self.text(QuotedPrintable.encode([Byte](utf8: literal + "a"))) == literal + "=\r\na")
            let escapes = String(repeating: "=3D", count: 25)
            #expect(Self.text(QuotedPrintable.encode([Byte](utf8: String(repeating: "=", count: 25)))) == escapes)
            #expect(
                Self.text(QuotedPrintable.encode([Byte](utf8: String(repeating: "=", count: 51))))
                    == escapes + "=\r\n" + escapes + "=\r\n=3D"
            )
        }

        @Test
        func `a hard line break starts the count of a line again`() {
            let half = String(repeating: "a", count: 40)
            #expect(Self.text(QuotedPrintable.encode([Byte](utf8: half + "\r\n" + half))) == half + "\r\n" + half)
        }

        @Test
        func `each octet has one quoted-printable form and reads back in either case`() {
            for octet in UInt8.min...UInt8.max {
                let hex = (octet < 16 ? "0" : "") + String(octet, radix: 16, uppercase: true)
                let isLiteral = (33...126).contains(octet) && octet != UInt8(ascii: "=")
                let bytes = [Byte(bitPattern: octet)]
                #expect(QuotedPrintable.encode(bytes) == (isLiteral ? bytes : [Byte](utf8: "=" + hex)))
                #expect(QuotedPrintable.decode([Byte](utf8: "=" + hex)) == bytes)
                #expect(QuotedPrintable.decode([Byte](utf8: "=" + hex.lowercased())) == bytes)
            }
        }

        @Test
        func `only a hexadecimal pair or a line break follows an equals sign`() {
            #expect(Self.text(QuotedPrintable.decode([Byte](utf8: "a=\r\nb=\nc=41"))) == "abcA")
            #expect(QuotedPrintable.decode([Byte](utf8: "=\r\n")) == [])
            #expect(QuotedPrintable.decode([Byte](utf8: "=\n")) == [])
            for text in ["=", "=4", "=\r", "=\ra", "=/0", "=0:", "=@0", "=0G", "=`0", "=0g"] {
                #expect(QuotedPrintable.decode([Byte](utf8: text)) == nil)
            }
        }
    }

    extension `Exact Output Tests` {

        @Test
        func `the first blank line ends the headers of a part`() throws {
            for (raw, content) in [
                ("X-a: 1\r\n\r\nb\n\nc", "b\n\nc"), ("X-a: 1\n\nb\n\nc", "b\n\nc"), ("X-a: 1\r\n\r\n", ""),
                ("X-a: 1\n\n", ""), ("X-a: 1\r\nX-b: 2\r\n\r\n\r\nc", "\r\nc"),
            ] {
                let part = try IETF.RFC.`2046`.BodyPart(binary: [Byte](utf8: raw))
                #expect(part.content.description == content)
                #expect(try part.headers[.init("X-a")] == "1")
            }
        }

        @Test
        func `an entity keeps every line of its content after the first blank line`() {
            for (raw, value, content) in [
                ("a: 1\r\n\r\n\r\nx\r\n", "1", "\r\nx\r\n"), ("a: 1\n\n\nx", "1", "\nx"), ("a: 1\r\rx", "1", "x"),
                ("a: 1\r\n", "1", ""), ("a: 1", "1", ""), ("a \t: \t1 \t\r\n\r\nx", "1", "x"), ("a:\r\n\r\nx", "", "x"),
            ] {
                let entity = IETF.RFC.`2046`.Entity(binary: [Byte](utf8: raw))
                #expect(Self.text(entity["a"]) == value)
                #expect(Self.text(entity.content) == content)
            }
        }
    }

    extension `Exact Output Tests` {
        @Test
        func `each header of an attachment is written once`() throws {
            let headers = Headers(
                contentDisposition: .init(type: .attachment),
                contentType: try .init(type: "text", subtype: "html"),
                contentTransferEncoding: .sevenBit
            )
            #expect(
                headers.description
                    == "Content-Disposition: attachment\r\nContent-Type: text/html\r\nContent-Transfer-Encoding: 7bit\r\n"
            )
        }

        @Test
        func `a multipart is written with its preamble, its parts and its epilogue`() throws {
            let part = IETF.RFC.`2046`.BodyPart(headers: Headers(), content: .init("a"))
            let multipart = try IETF.RFC.`2046`.Multipart(
                subtype: .mixed,
                parts: [part, part],
                boundary: .init("b"),
                preamble: "before",
                epilogue: "after"
            )
            #expect(
                Self.text([Byte](multipart))
                    == "before\r\n--b\r\n\r\na\r\n--b\r\n\r\na\r\n--b--\r\nafter\r\n"
            )
        }

        @Test
        func `a long content type is folded, but not beside form data`() throws {
            let (first, second) = (String(repeating: "a", count: 40), String(repeating: "b", count: 40))
            func written(_ type: IETF.RFC.`2183`.DispositionType) throws -> String {
                Headers(
                    contentDisposition: .init(type: type),
                    contentType: try .init(type: "a", subtype: "b", parameters: [.init("x"): first, .init("y"): second])
                ).description
            }
            #expect(
                try written(.formData)
                    == "Content-Disposition: form-data\r\nContent-Type: a/b; x=\(first); y=\(second)\r\n"
            )
            #expect(
                try written(.attachment)
                    == "Content-Disposition: attachment\r\nContent-Type: a/b; x=\(first);\r\n y=\(second)\r\n"
            )
        }

        @Test
        func `each other header stands on a line of its own`() throws {
            let headers = Headers(custom: [
                .init(name: try .init("X-a"), value: 1), .init(name: try .init("X-b"), value: 2),
            ])
            #expect(headers.description == "X-a: 1\r\nX-b: 2\r\n")
        }
    }
#endif
