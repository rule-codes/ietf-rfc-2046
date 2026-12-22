#if Coder
    import ASCII
    import Byte
    import IETF_RFC_2045
    import IETF_RFC_2046
    import Testing

    enum `QuotedPrintable Tests` {}

    extension `QuotedPrintable Tests` {
        @Suite
        struct `Quoted-printable content` {
            @Test
            func `Serialize with quoted-printable encoding applies encoding`() throws {
                let part = IETF.RFC.`2046`.BodyPart(
                    headers: IETF.RFC.`2046`.BodyPart.Headers(
                        contentType: .textPlainUTF8,
                        contentTransferEncoding: .quotedPrintable
                    ),
                    content: IETF.RFC.`2046`.BodyPart.Content(
                        [Byte](utf8: "a=b") + [Byte(bitPattern: 0x0F)]
                    )
                )

                let string = String(decoding: [Byte](part), as: UTF8.self)

                #expect(string.contains("Content-Transfer-Encoding: quoted-printable"))
                #expect(string.hasSuffix("a=3Db=0F"))
            }

            @Test
            func `Quoted-printable codec round-trips arbitrary bytes`() throws {
                let payload: [Byte] = (UInt8.min...UInt8.max).map(Byte.init(bitPattern:))
                let encoded = IETF.RFC.`2046`.QuotedPrintable.encode(payload)

                #expect(encoded.allSatisfy { $0.bitPattern < 0x80 })
                #expect(IETF.RFC.`2046`.QuotedPrintable.decode(encoded) == payload)
            }

            @Test
            func `Quoted-printable encoded lines stay within 76 characters`() throws {
                let payload = [Byte](repeating: ASCII.Code.equalsSign.byte, count: 100)
                let encoded = IETF.RFC.`2046`.QuotedPrintable.encode(payload)
                let lines = String(decoding: encoded, as: UTF8.self).split(
                    separator: "\r\n",
                    omittingEmptySubsequences: false
                )

                #expect(lines.allSatisfy { $0.count <= 76 })
            }
        }
    }

    extension `QuotedPrintable Tests` {
        @Suite
        struct `Quoted-printable line breaks` {
            @Test
            func `quoted-printable keeps a CRLF as a line break`() {
                let encoded = IETF.RFC.`2046`.QuotedPrintable.encode([Byte](utf8: "a\r\nb\n"))

                #expect(encoded == [Byte](utf8: "a\r\nb=0A"))
            }
        }
    }
#endif
