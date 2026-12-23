public import Byte

extension IETF.RFC.`2046`.Multipart {

    @frozen
    public enum Event: Hashable, Sendable {

        case fields([IETF.RFC.`2046`.Entity.Field])

        case content(ArraySlice<Byte>)

        case partEnd

        case end
    }
}
