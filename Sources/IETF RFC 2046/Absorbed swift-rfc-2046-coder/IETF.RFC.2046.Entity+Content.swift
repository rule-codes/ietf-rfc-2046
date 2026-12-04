#if Coder
    public import Byte

    extension IETF.RFC.`2046`.Entity {

        public var content: [Byte]? {
            switch body {
            case .discrete(let bytes):
                IETF.RFC.`2046`.BodyPart.Content.decoding(bytes, transferEncoding: transferEncoding)

            case .multipart, .message:
                nil
            }
        }
    }
#endif
