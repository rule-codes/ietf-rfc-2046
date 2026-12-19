import IETF_RFC_2045
import IETF_RFC_2046
import Testing

enum `IETF.RFC.2046.Multipart Tests` {}

extension `IETF.RFC.2046.Multipart Tests` {
    @Suite
    struct `Content-Type of a multipart body` {

        @Test
        func `Init rejects additional parameter values that cannot be represented`() throws {
            let part = IETF.RFC.`2046`.BodyPart(
                headers: IETF.RFC.`2046`.BodyPart.Headers(contentType: .textPlainUTF8),
                content: IETF.RFC.`2046`.BodyPart.Content("x")
            )
            let boundary = try IETF.RFC.`2046`.Boundary("b")
            let start = try IETF.RFC.`2045`.Parameter.Name("start")
            #expect(throws: IETF.RFC.`2046`.Multipart.Error.self) {
                _ = try IETF.RFC.`2046`.Multipart(
                    subtype: .related,
                    parts: [part],
                    boundary: boundary,
                    additionalParameters: [start: "x\r\nX-Injected: evil"]
                )
            }
        }

        @Test
        func `ContentType is built structurally with parameters intact`() throws {
            let part = IETF.RFC.`2046`.BodyPart(
                headers: IETF.RFC.`2046`.BodyPart.Headers(contentType: .textPlainUTF8),
                content: IETF.RFC.`2046`.BodyPart.Content("x")
            )
            let boundary = try IETF.RFC.`2046`.Boundary("simple boundary")
            let typeParameter = try IETF.RFC.`2045`.Parameter.Name("type")
            let multipart = try IETF.RFC.`2046`.Multipart(
                subtype: .related,
                parts: [part],
                boundary: boundary,
                additionalParameters: [typeParameter: "text/plain; not really"]
            )
            let contentType = try multipart.contentType
            #expect(contentType.type.description == "multipart")
            #expect(contentType.subtype.description == "related")
            #expect(contentType.parameters[.boundary] == "simple boundary")
            #expect(contentType.parameters[typeParameter] == "text/plain; not really")
        }
    }
}
