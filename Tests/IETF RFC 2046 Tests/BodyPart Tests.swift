import Byte
import IETF_RFC_2045
import IETF_RFC_2046
import Testing

enum `BodyPart Tests` {}

extension `BodyPart Tests` {
    @Suite
    struct `BodyPart - Core initialization` {
        @Test
        func `Initialize with headers and Content`() throws {
            let headers = IETF.RFC.`2046`.BodyPart.Headers(
                contentType: .textPlainUTF8
            )
            let content = IETF.RFC.`2046`.BodyPart.Content([Byte](utf8: "Hello"))

            let part = IETF.RFC.`2046`.BodyPart(headers: headers, content: content)

            #expect(part.headers == headers)
            #expect(part.content.rawValue == [Byte](utf8: "Hello"))
        }

        @Test
        func `Initialize with empty Content`() throws {
            let headers = IETF.RFC.`2046`.BodyPart.Headers(
                contentType: .textPlainUTF8
            )
            let content = IETF.RFC.`2046`.BodyPart.Content([])

            let part = IETF.RFC.`2046`.BodyPart(headers: headers, content: content)

            #expect(part.content.description.isEmpty)
        }

        @Test
        func `Initialize from a content type and text`() throws {
            let part = IETF.RFC.`2046`.BodyPart(contentType: .textPlainUTF8, text: "Hello, World!")

            #expect(part.contentType == .textPlainUTF8)
            #expect(part.transferEncoding == .eightBit)
            #expect(part.content.rawValue == [Byte](utf8: "Hello, World!"))
        }
    }
}

extension `BodyPart Tests` {
    @Suite
    struct `BodyPart Content - Value semantics` {
        @Test
        func `Content from text string`() throws {
            let content = IETF.RFC.`2046`.BodyPart.Content("Hello, World!")

            #expect(content.rawValue == [Byte](utf8: "Hello, World!"))
            #expect(content.description == "Hello, World!")
        }

        @Test
        func `Content from bytes`() throws {
            let bytes: [Byte] = [Byte](utf8: "Hello")
            let content = IETF.RFC.`2046`.BodyPart.Content(bytes)

            #expect(content.rawValue == bytes)
            #expect(content.description == "Hello")
        }

        @Test
        func `Content from any byte collection`() throws {
            let bytes: [Byte] = [Byte](utf8: "Hello")
            let content = IETF.RFC.`2046`.BodyPart.Content(binary: bytes[...])

            #expect(content.rawValue == bytes)
        }

        @Test
        func `Content text accessor returns string for valid UTF-8`() throws {
            let content = IETF.RFC.`2046`.BodyPart.Content("Hello 🌍")

            #expect(content.description == "Hello 🌍")
        }
    }
}

extension `BodyPart Tests` {
    @Suite
    struct `BodyPart - Hashable and Equatable` {
        @Test
        func `Same parts are equal`() throws {
            let headers = IETF.RFC.`2046`.BodyPart.Headers(contentType: .textPlainUTF8)
            let content = IETF.RFC.`2046`.BodyPart.Content("Hello")

            let a = IETF.RFC.`2046`.BodyPart(headers: headers, content: content)
            let b = IETF.RFC.`2046`.BodyPart(headers: headers, content: content)

            #expect(a == b)
        }

        @Test
        func `Different content makes parts not equal`() throws {
            let headers = IETF.RFC.`2046`.BodyPart.Headers(contentType: .textPlainUTF8)

            let a = IETF.RFC.`2046`.BodyPart(headers: headers, content: IETF.RFC.`2046`.BodyPart.Content("Hello"))
            let b = IETF.RFC.`2046`.BodyPart(headers: headers, content: IETF.RFC.`2046`.BodyPart.Content("World"))

            #expect(a != b)
        }
    }
}

extension `BodyPart Tests` {
    @Suite
    struct `BodyPart Content - Text as it is sent` {
        @Test
        func `line breaks become CRLF`() {
            let content = IETF.RFC.`2046`.BodyPart.Content(text: [Byte](utf8: "a\nb\rc\r\nd\n\ne"))

            #expect(content.rawValue == [Byte](utf8: "a\r\nb\r\nc\r\nd\r\n\r\ne"))
        }

        @Test
        func `the transfer encoding follows the octets and the longest line`() {
            typealias Content = IETF.RFC.`2046`.BodyPart.Content

            #expect(Content("a").textTransferEncoding == .sevenBit)
            #expect(Content("é").textTransferEncoding == .eightBit)
            #expect(Content(String(repeating: "a", count: 998) + "\r\nb").textTransferEncoding == .sevenBit)
            #expect(Content(String(repeating: "a", count: 999)).textTransferEncoding == .quotedPrintable)
        }
    }
}
