public import IETF_RFC_2045

extension IETF.RFC.`2046` {

    public struct BodyPart: Hashable, Sendable {

        public let headers: Headers

        public let content: Content

        public init(headers: Headers, content: Content) {
            self.headers = headers
            self.content = content
        }
    }
}

extension IETF.RFC.`2046`.BodyPart {

    public init(
        contentType: IETF.RFC.`2045`.ContentType,
        text: some StringProtocol
    ) {
        self.init(
            headers: Headers(
                contentType: contentType,
                contentTransferEncoding: .eightBit
            ),
            content: Content(text)
        )
    }
}

extension IETF.RFC.`2046`.BodyPart {

    public var contentType: IETF.RFC.`2045`.ContentType? {
        headers.contentType
    }

    public var transferEncoding: IETF.RFC.`2045`.ContentTransferEncoding? {
        headers.contentTransferEncoding
    }
}
