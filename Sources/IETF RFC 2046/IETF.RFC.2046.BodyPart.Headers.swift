public import IETF_RFC_2045
public import IETF_RFC_2183
public import IETF_RFC_5322

extension IETF.RFC.`2046`.BodyPart {

    public struct Headers: Hashable, Sendable {

        public var contentDisposition: IETF.RFC.`2183`.ContentDisposition?

        public var contentType: IETF.RFC.`2045`.ContentType?

        public var contentTransferEncoding: IETF.RFC.`2045`.ContentTransferEncoding?

        public var custom: [IETF.RFC.`5322`.Header]

        public init(
            contentDisposition: IETF.RFC.`2183`.ContentDisposition? = nil,
            contentType: IETF.RFC.`2045`.ContentType? = nil,
            contentTransferEncoding: IETF.RFC.`2045`.ContentTransferEncoding? = nil,
            custom: [IETF.RFC.`5322`.Header] = []
        ) {
            self.contentDisposition = contentDisposition
            self.contentType = contentType
            self.contentTransferEncoding = contentTransferEncoding
            self.custom = custom
        }
    }
}
