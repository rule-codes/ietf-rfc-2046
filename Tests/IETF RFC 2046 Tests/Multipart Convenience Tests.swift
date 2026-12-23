import IETF_RFC_2045
import Testing

@testable import IETF_RFC_2046

extension IETF.RFC.`2046`.Multipart {

    @Suite
    struct Convenience {

        @Test
        func `alternative holds a plain and an HTML part`() throws {
            let multipart = try IETF.RFC.`2046`.Multipart.alternative(
                textContent: "Hello",
                htmlContent: "<p>Hello</p>"
            )

            #expect(multipart.subtype == .alternative)
            #expect(multipart.parts.count == 2)
        }

        @Test
        func `mixed keeps its parts`() throws {
            let alternative = try IETF.RFC.`2046`.Multipart.alternative(textContent: "a", htmlContent: "<p>a</p>")
            let multipart = try IETF.RFC.`2046`.Multipart.mixed(parts: alternative.parts)

            #expect(multipart.subtype == .mixed)
            #expect(multipart.parts.count == 2)
        }
    }
}

extension IETF.RFC.`2046`.Multipart.Convenience {
    @Test
    func `a multipart declares 8bit only when a part needs it`() throws {
        #expect(try IETF.RFC.`2046`.Multipart.alternative(textContent: "a", htmlContent: "b").transferEncoding == .sevenBit)
        #expect(try IETF.RFC.`2046`.Multipart.alternative(textContent: "é", htmlContent: "b").transferEncoding == .eightBit)
    }

    @Test
    func `a multipart declares 8bit when only its preamble or epilogue needs it`() throws {
        let parts = try IETF.RFC.`2046`.Multipart.alternative(textContent: "a", htmlContent: "b").parts
        let boundary = try IETF.RFC.`2046`.Boundary("frontier")
        let preamble = try IETF.RFC.`2046`.Multipart(subtype: .mixed, parts: parts, boundary: boundary, preamble: "é")
        let epilogue = try IETF.RFC.`2046`.Multipart(subtype: .mixed, parts: parts, boundary: boundary, epilogue: "é")
        #expect(preamble.transferEncoding == .eightBit)
        #expect(epilogue.transferEncoding == .eightBit)
    }
}
