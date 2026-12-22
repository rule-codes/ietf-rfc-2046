#if Coder
    import Byte
    import IETF_RFC_2045
    import IETF_RFC_2046
    import IETF_RFC_2183
    import IETF_RFC_5322
    import Testing

    @Suite
    struct `Public Surface Tests` {
        @Test
        func `raw values give the value they were read from`() throws {
            let boundary = try #require(IETF.RFC.`2046`.Boundary(rawValue: "frontier"))
            #expect(boundary.rawValue == "frontier")
            #expect(IETF.RFC.`2046`.Boundary(rawValue: "") == nil)

            let subtype = try #require(IETF.RFC.`2046`.Multipart.Subtype(rawValue: "Mixed"))
            #expect(subtype == .mixed)
            #expect(Set([subtype, .mixed]).count == 1)
            #expect(IETF.RFC.`2046`.Multipart.Subtype(rawValue: "") == nil)

            let content = try #require(IETF.RFC.`2046`.BodyPart.Content(rawValue: [Byte](utf8: "a")))
            #expect([Byte](content) == [Byte](utf8: "a"))
        }

        @Test
        func `headers are set by name`() {
            var headers = IETF.RFC.`2046`.BodyPart.Headers()
            headers[.contentDisposition] = "attachment"
            headers[.contentTransferEncoding] = "base64"
            #expect(headers[.contentDisposition] == "attachment")
            #expect(headers[.contentTransferEncoding] == "base64")

            headers[.contentDisposition] = ""
            headers[.contentTransferEncoding] = ""
            #expect(headers[.contentDisposition] == nil)
            #expect(headers[.contentTransferEncoding] == nil)
        }

        @Test
        func `a multipart with a preamble and an epilogue is written and read back`() throws {
            let multipart = try IETF.RFC.`2046`.Multipart(
                subtype: .mixed,
                parts: [.init(contentType: .textPlain, text: "Hello")],
                boundary: IETF.RFC.`2046`.Boundary("frontier"),
                preamble: "before",
                epilogue: "after"
            )
            let read = try IETF.RFC.`2046`.Multipart(binary: [Byte](multipart), boundary: multipart.boundary)
            #expect(read.preamble == "before")
            #expect(read.epilogue == "after")
            #expect(read.parts.count == 1)
        }

        @Test
        func `content that is not in its transfer encoding is refused`() throws {
            let part = "Content-Transfer-Encoding: base64\r\n\r\n!!!"
            #expect(throws: IETF.RFC.`2046`.BodyPart.Error.invalidTransferEncodedContent("content is not valid base64")) {
                try IETF.RFC.`2046`.BodyPart(binary: [Byte](utf8: part))
            }
            let boundary = try IETF.RFC.`2046`.Boundary("frontier")
            #expect(throws: IETF.RFC.`2046`.Multipart.Error.invalidBodyPart("content is not valid base64")) {
                try IETF.RFC.`2046`.Multipart(
                    binary: [Byte](utf8: "--frontier\r\n\(part)\r\n--frontier--\r\n"),
                    boundary: boundary
                )
            }
        }

        @Test
        func `a boundary and a subtype compare with their text`() throws {
            #expect(try IETF.RFC.`2046`.Boundary("frontier") == "frontier")
            #expect(IETF.RFC.`2046`.Multipart.Subtype.mixed == "MIXED")
        }

        @Test
        func `a part without a blank line is all headers`() throws {
            let multipart = try IETF.RFC.`2046`.Multipart(
                binary: [Byte](utf8: "--frontier\r\nContent-Type: text/plain\r\n--frontier--\r\n"),
                boundary: IETF.RFC.`2046`.Boundary("frontier")
            )
            #expect(multipart.parts.first?.contentType == .textPlain)
            #expect(multipart.parts.first?.content.rawValue == [])
        }

        @Test
        func `a field with a blank value has an empty value`() {
            let entity = IETF.RFC.`2046`.Entity(binary: [Byte](utf8: "X-Empty:   \r\n\r\nbody"))
            #expect(entity.fields.map(\.value) == [[]])
        }
    }
#endif
