public import IETF_RFC_2045

extension IETF.RFC.`2046` {

    public struct Entity: Sendable, Hashable {

        public let fields: [IETF.RFC.`2046`.Entity.Field]

        public let contentType: IETF.RFC.`2045`.ContentType

        public let body: IETF.RFC.`2046`.Entity.Body

        public init(
            fields: [IETF.RFC.`2046`.Entity.Field],
            contentType: IETF.RFC.`2045`.ContentType,
            body: IETF.RFC.`2046`.Entity.Body
        ) {
            self.fields = fields
            self.contentType = contentType
            self.body = body
        }
    }
}
