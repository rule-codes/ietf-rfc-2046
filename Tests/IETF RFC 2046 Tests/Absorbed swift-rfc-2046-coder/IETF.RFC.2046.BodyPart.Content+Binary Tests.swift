#if Coder
    import ASCII
    import Byte
    import IETF_RFC_2045
    import IETF_RFC_2046
    import Testing

    @Suite
    struct `IETF.RFC.2046.BodyPart.Content+Binary Tests` {

        static func letter(_ content: [Byte]) throws -> [Byte] {
            let multipart = try IETF.RFC.`2046`.Multipart(
                subtype: .mixed,
                parts: [
                    IETF.RFC.`2046`.BodyPart(
                        headers: IETF.RFC.`2046`.BodyPart.Headers(contentType: .textPlainUTF8),
                        content: IETF.RFC.`2046`.BodyPart.Content("Hello")
                    ),
                    IETF.RFC.`2046`.BodyPart(
                        headers: IETF.RFC.`2046`.BodyPart.Headers(
                            contentType: .applicationOctetStream,
                            contentTransferEncoding: .base64
                        ),
                        content: IETF.RFC.`2046`.BodyPart.Content(content)
                    ),
                ],
                boundary: IETF.RFC.`2046`.Boundary("letter")
            )
            return [Byte](utf8: "Content-Type: multipart/mixed; boundary=letter\r\n\r\n") + [Byte](multipart)
        }

        static func attachment(_ letter: [Byte]) -> [Byte]? {
            switch IETF.RFC.`2046`.Entity(binary: letter).body {
            case .multipart(let multipart): multipart.parts.last?.content
            case .discrete, .message: nil
            }
        }

        @Test
        func `a letter with an attachment of 1 MB has no line above 76 characters and comes back`() throws {
            let content = (0..<1_000_000).map { Byte(bitPattern: UInt8(truncatingIfNeeded: $0 &* 31)) }
            let letter = try Self.letter(content)
            let longest = letter.split { $0 == ASCII.Code.cr.byte || $0 == ASCII.Code.lf.byte }.map(\.count).max()

            #expect(longest == 76)
            #expect(Self.attachment(letter) == content)
        }

        @Test(arguments: [0, 1, 54, 57, 58, 111, 114, 115])
        func `an attachment around one and two lines comes back`(count: Int) throws {
            let content = [Byte](repeating: Byte(bitPattern: 0xFF), count: count)

            #expect(Self.attachment(try Self.letter(content)) == content)
        }

        @Test
        func `a part written as one long line is still read`() throws {
            let line = String(repeating: "TWFu", count: 400)
            let part = try IETF.RFC.`2046`.BodyPart(
                binary: [Byte](utf8: "Content-Transfer-Encoding: base64\r\n\r\n" + line)
            )

            #expect(part.content.rawValue == [Byte](utf8: String(repeating: "Man", count: 400)))
        }
    }
#endif
