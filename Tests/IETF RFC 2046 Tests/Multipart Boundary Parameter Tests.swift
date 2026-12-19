import IETF_RFC_2045
import IETF_RFC_2046
import Testing

enum `Multipart Boundary Parameter Tests` {}

extension `Multipart Boundary Parameter Tests` {
    @Suite
    struct `Multipart boundary parameter` {
        private static let part = IETF.RFC.`2046`.BodyPart(
            headers: IETF.RFC.`2046`.BodyPart.Headers(contentType: .textPlainUTF8),
            content: IETF.RFC.`2046`.BodyPart.Content("x")
        )

        @Test
        func `an additional boundary parameter is refused`() throws {
            let boundary = try IETF.RFC.`2046`.Boundary("real")
            #expect(throws: IETF.RFC.`2046`.Multipart.Error.self) {
                try IETF.RFC.`2046`.Multipart(
                    subtype: .mixed,
                    parts: [Self.part],
                    boundary: boundary,
                    additionalParameters: [.boundary: "other"]
                )
            }
        }
    }
}
