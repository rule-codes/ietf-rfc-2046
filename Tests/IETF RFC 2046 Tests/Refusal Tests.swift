#if Coder
    import Byte
    import Coder
    import IETF_RFC_2045
    import IETF_RFC_2046
    import IETF_RFC_2183
    import IETF_RFC_5322
    import Testing

    @Suite
    struct `Refusal Tests` {
        typealias BodyPart = IETF.RFC.`2046`.BodyPart
        typealias Boundary = IETF.RFC.`2046`.Boundary
        typealias Entity = IETF.RFC.`2046`.Entity
        typealias Multipart = IETF.RFC.`2046`.Multipart

        static func parts(_ entity: Entity) -> [Entity] {
            if case .multipart(let multipart) = entity.body { multipart.parts } else { [] }
        }

        static func text(_ bytes: [Byte]?) -> String? {
            bytes.map { String(decoding: $0.map(\.bitPattern), as: UTF8.self) }
        }
    }

    extension `Refusal Tests` {

        @Test
        func `a coder that refuses its input gives the input back whole`() throws {
            var input = [Byte](utf8: "no colon\r\n\r\nrest")[...]
            let whole = input
            #expect(throws: BodyPart.Error.invalidHeaders("\(BodyPart.Headers.Error.invalidHeaderLine("no colon"))")) {
                try BodyPart.coder.parse(&input)
            }
            #expect(input == whole)
            #expect(throws: BodyPart.Headers.Error.invalidHeaderLine("no colon")) {
                try BodyPart.Headers.coder.parse(&input)
            }
            #expect(input == whole)
            #expect(throws: Multipart.Error.emptyParts) {
                try Multipart.coder(boundary: Boundary("b")).parse(&input)
            }
            #expect(input == whole)

            input = [Byte](utf8: "a!b\r\nrest")[...]
            #expect(throws: Boundary.Error.self) { try Boundary.coder.parse(&input) }
            #expect(input == [Byte](utf8: "a!b\r\nrest")[...])

            input = [Byte](utf8: ";rest")[...]
            #expect(throws: Multipart.Subtype.Error.empty) { try Multipart.Subtype.coder.parse(&input) }
            #expect(input == [Byte](utf8: ";rest")[...])

            input = [Byte](utf8: "é;rest")[...]
            #expect(throws: Multipart.Subtype.Error.notASCII("é")) { try Multipart.Subtype.coder.parse(&input) }
            #expect(input == [Byte](utf8: "é;rest")[...])
        }

        @Test
        func `a coder leaves what stands after its value`() throws {
            var input = [Byte](utf8: "b\r\nrest")[...]
            #expect(try Boundary.coder.parse(&input) == "b")
            #expect(input == [Byte](utf8: "\r\nrest")[...])

            input = [Byte](utf8: "mixed; a=b")[...]
            #expect(try Multipart.Subtype.coder.parse(&input) == .mixed)
            #expect(input == [Byte](utf8: "; a=b")[...])
        }

        @Test
        func `a boundary past ASCII is refused as text and as bytes`() {
            #expect(throws: Boundary.Error.notASCII("é")) { try Boundary("é") }
            #expect(throws: Boundary.Error.notASCII("é")) { try Boundary(ascii: [Byte](utf8: "é")) }
        }

        @Test
        func `a header value that its type refuses is absent`() throws {
            let headers = try BodyPart.Headers(ascii: [Byte](utf8: "Content-Disposition: ;\r\n"))
            #expect(headers.contentDisposition == nil)

            var set = BodyPart.Headers(contentType: .textPlain)
            set[.contentType] = "no separator"
            #expect(set.contentType == nil)

            let entity = Entity(binary: [Byte](utf8: "Content-Transfer-Encoding: other\r\n\r\nx"))
            #expect(entity.transferEncoding == nil)
        }

        @Test
        func `a part with a malformed header refuses the whole multipart`() throws {
            #expect(
                throws: Multipart.Error.invalidBodyPart("Headers: \(BodyPart.Headers.Error.invalidHeaderLine("no colon"))")
            ) {
                try Multipart(binary: [Byte](utf8: "--b\r\nno colon\r\n\r\n\r\n--b--"), boundary: Boundary("b"))
            }
        }

        @Test
        func `a subtype that is no media type name has no content type`() throws {
            let multipart = try Multipart(
                subtype: .init("a b"),
                parts: [.init(contentType: .textPlain, text: "x")],
                boundary: Boundary("b")
            )
            #expect(throws: Multipart.Error.invalidSubtype("a b")) { try multipart.contentType }
        }
    }

    extension `Refusal Tests` {

        @Test
        func `an entity made of entities has no content of its own`() {
            for raw in ["Content-Type: message/rfc822\r\n\r\nx", "Content-Type: multipart/mixed; boundary=b\r\n\r\n--b--"] {
                #expect(Entity(binary: [Byte](utf8: raw)).content == nil)
            }
        }

        @Test
        func `a multipart cut short keeps the lines and the fields it holds`() {
            let start = "Content-Type: multipart/mixed; boundary=b\r\n\r\n--b\r\nX-a: 1"
            #expect(Self.parts(Entity(binary: [Byte](utf8: start))).map { Self.text($0["X-a"]) } == ["1"])
            let content = Self.parts(Entity(binary: [Byte](utf8: start + "\r\n\r\none\r\ntwo\r\n"))).first?.content
            #expect(Self.text(content) == "one\r\ntwo")
        }

        @Test
        func `a closing boundary at the very end closes the multipart`() throws {
            let multipart = try Multipart(binary: [Byte](utf8: "--b\r\n\r\nx\r\n--b--"), boundary: Boundary("b"))
            #expect(multipart.parts.map(\.content.description) == ["x"])
        }

        @Test
        func `each error says what is wrong`() {
            #expect(BodyPart.Headers.Error.emptyHeaderName.description == "Header name cannot be empty")
            #expect(Boundary.Error.notASCII("é").description == "Boundary 'é' contains a non-ASCII byte")
            #expect(
                Multipart.Error.missingBoundary.description == "Multipart Content-Type requires boundary parameter"
            )
            #expect(Multipart.Error.invalidSubtype("a b").description == "Invalid multipart subtype: 'a b'")
        }
    }

    extension `Refusal Tests` {

        @Test
        func `the transfer encoding of a multipart follows its parts and the text around them`() throws {
            func encoding(
                _ parts: [(IETF.RFC.`2045`.ContentTransferEncoding?, String)],
                preamble: String? = nil
            ) throws -> IETF.RFC.`2045`.ContentTransferEncoding {
                try Multipart(
                    subtype: .mixed,
                    parts: parts.map { .init(headers: .init(contentTransferEncoding: $0), content: .init($1)) },
                    boundary: Boundary("b"),
                    preamble: preamble
                ).transferEncoding
            }
            #expect(try encoding([(.base64, "é"), (.quotedPrintable, "é"), (nil, "e")]) == .sevenBit)
            #expect(try encoding([(.base64, "e"), (nil, "é")]) == .eightBit)
            #expect(try encoding([(nil, "é"), (.binary, "e")]) == .binary)
            #expect(try encoding([(nil, "e")], preamble: "é") == .eightBit)
        }

        @Test
        func `text with a line above the limit becomes quoted-printable`() {
            for (count, encoding) in [
                (998, IETF.RFC.`2045`.ContentTransferEncoding.eightBit), (999, .quotedPrintable),
            ] {
                let part = BodyPart(contentType: .textPlain, text: String(repeating: "a", count: count))
                #expect(part.transferEncoding == encoding)
            }
        }
    }
#endif
