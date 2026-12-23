#if Coder
    import Byte
    import IETF_RFC_2045
    import IETF_RFC_2046
    import IETF_RFC_2183
    import Testing

    enum `Line Length Tests` {}

    extension `Line Length Tests` {

        @Suite
        struct Test {

            @Suite
            struct Unit {}
        }
    }

    extension `Line Length Tests`.Test.Unit {

        @Test
        func `base64 content is broken into lines of 76 characters and reads back`() throws {
            let content = (0..<1000).map { Byte(bitPattern: UInt8(truncatingIfNeeded: $0)) }
            let part = IETF.RFC.`2046`.BodyPart(
                headers: .init(contentTransferEncoding: .base64),
                content: .init(content)
            )

            let wire = [Byte](part)
            let lines = String(decoding: wire.map(\.bitPattern), as: UTF8.self).split(separator: "\r\n")

            #expect(lines.allSatisfy { $0.utf8.count <= 76 })
            #expect(try IETF.RFC.`2046`.BodyPart(binary: wire).content.rawValue == content)
        }

        @Test
        func `a long header is folded between parameters and reads back`() throws {
            let disposition = IETF.RFC.`2183`.ContentDisposition(
                type: .attachment,
                parameters: .init(extensionParameters: [
                    try .init("x-first"): try .init(String(repeating: "a", count: 40)),
                    try .init("x-second"): try .init(String(repeating: "; ", count: 20)),
                ])
            )
            let headers = IETF.RFC.`2046`.BodyPart.Headers(contentDisposition: disposition)

            let lines = headers.description.split(separator: "\r\n")

            #expect(lines.count == 3)
            #expect(lines.allSatisfy { $0.utf8.count <= 78 })
            let part = IETF.RFC.`2046`.BodyPart(headers: headers, content: .init([]))
            #expect(try IETF.RFC.`2046`.BodyPart(binary: [Byte](part)).headers.contentDisposition == disposition)
        }

        @Test
        func `a form data header is not folded`() throws {
            let name = try IETF.RFC.`2183`.ParameterName("x-first")
            let value = try IETF.RFC.`2183`.ParameterValue(String(repeating: "a", count: 80))
            let disposition = IETF.RFC.`2183`.ContentDisposition(
                type: .formData,
                parameters: .init(extensionParameters: [name: value])
            )
            let headers = IETF.RFC.`2046`.BodyPart.Headers(contentDisposition: disposition)

            #expect(headers.description.split(separator: "\r\n").count == 1)
        }
    }
#endif
