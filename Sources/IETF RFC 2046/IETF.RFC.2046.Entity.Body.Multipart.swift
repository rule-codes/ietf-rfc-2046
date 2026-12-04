public import Byte

extension IETF.RFC.`2046`.Entity.Body {

    public struct Multipart: Sendable, Hashable {

        public let subtype: IETF.RFC.`2046`.Multipart.Subtype

        public let preamble: [Byte]

        public let parts: [IETF.RFC.`2046`.Entity]

        public let epilogue: [Byte]

        public init(
            subtype: IETF.RFC.`2046`.Multipart.Subtype,
            preamble: [Byte],
            parts: [IETF.RFC.`2046`.Entity],
            epilogue: [Byte]
        ) {
            self.subtype = subtype
            self.preamble = preamble
            self.parts = parts
            self.epilogue = epilogue
        }
    }
}
