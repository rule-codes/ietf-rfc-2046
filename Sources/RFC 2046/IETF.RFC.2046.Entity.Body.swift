public import Byte

extension IETF.RFC.`2046`.Entity {

    public indirect enum Body: Sendable, Hashable {

        case discrete([Byte])

        case multipart(IETF.RFC.`2046`.Entity.Body.Multipart)

        case message(IETF.RFC.`2046`.Entity)
    }
}
