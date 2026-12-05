import Foundation
import IETF_RFC_2046
import IETF_RFC_2046_Foundation_Integration
import IETF_RFC_2045
import IETF_RFC_2183
import IETF_RFC_5322
import Testing

enum `BodyPart.Headers Codable Tests` {}

extension `BodyPart.Headers Codable Tests` {
    @Suite
    struct `BodyPart.Headers - Codable` {
        @Test
        func `Round-trip encoding preserves headers`() throws {
            let original = try IETF.RFC.`2046`.BodyPart.Headers(
                contentDisposition: .inline(),
                contentType: .textPlainUTF8,
                contentTransferEncoding: .base64,
                custom: [IETF.RFC.`5322`.Header(name: .init("X-Custom"), value: .init("value"))]
            )

            let encoder = JSONEncoder()
            let decoder = JSONDecoder()

            let data = try encoder.encode(original)
            let decoded = try decoder.decode(IETF.RFC.`2046`.BodyPart.Headers.self, from: data)

            #expect(decoded.contentDisposition == original.contentDisposition)
            #expect(decoded.contentType == original.contentType)
            #expect(decoded.contentTransferEncoding == original.contentTransferEncoding)
            #expect(decoded.custom == original.custom)
        }

        @Test
        func `Empty headers encode and decode correctly`() throws {
            let original = IETF.RFC.`2046`.BodyPart.Headers()

            let encoder = JSONEncoder()
            let decoder = JSONDecoder()

            let data = try encoder.encode(original)
            let decoded = try decoder.decode(IETF.RFC.`2046`.BodyPart.Headers.self, from: data)

            #expect(decoded == original)
        }
    }
}
