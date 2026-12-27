import Foundation
import IETF_RFC_2045
import IETF_RFC_2046
import IETF_RFC_2046_Foundation_Integration
import Testing

@Suite
struct `Multipart Codable Tests` {
    @Test
    func `a multipart survives encoding and decoding`() throws {
        let original = try IETF.RFC.`2046`.Multipart(
            subtype: .alternative,
            parts: [.init(contentType: .textPlain, text: "Hello")],
            boundary: IETF.RFC.`2046`.Boundary("frontier"),
            preamble: "before",
            epilogue: "after",
            additionalParameters: [.init("type"): "text/plain"]
        )
        let decoded = try JSONDecoder().decode(
            IETF.RFC.`2046`.Multipart.self,
            from: JSONEncoder().encode(original)
        )
        #expect(decoded == original)
    }

    @Test
    func `absent optional members decode as empty`() throws {
        let json = #"{"subtype":"mixed","boundary":"frontier","parts":[{"headers":{},"content":[97]}]}"#
        let decoded = try JSONDecoder().decode(IETF.RFC.`2046`.Multipart.self, from: Data(json.utf8))
        #expect(decoded.additionalParameters.isEmpty)
        #expect(decoded.parts.first?.headers.custom.isEmpty == true)
    }

    @Test
    func `a multipart without parts is refused`() {
        let json = #"{"subtype":"mixed","boundary":"frontier","parts":[]}"#
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(IETF.RFC.`2046`.Multipart.self, from: Data(json.utf8))
        }
    }

    @Test
    func `a subtype that is empty or past ASCII is refused`() {
        for subtype in ["", "é"] {
            let json = "[\"\(subtype)\"]"
            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode([IETF.RFC.`2046`.Multipart.Subtype].self, from: Data(json.utf8))
            }
        }
    }
}
