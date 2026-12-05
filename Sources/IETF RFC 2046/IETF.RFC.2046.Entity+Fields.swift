public import Byte
public import IETF_RFC_2045

extension IETF.RFC.`2046`.Entity {

    public subscript(name: String) -> [Byte]? {
        fields.first { $0.name.lowercased() == name.lowercased() }?.value
    }

    public var transferEncoding: IETF.RFC.`2045`.ContentTransferEncoding? {
        self["Content-Transfer-Encoding"].flatMap { value in
            do throws(IETF.RFC.`2045`.ContentTransferEncoding.Error) {
                return try IETF.RFC.`2045`.ContentTransferEncoding(ascii: value)
            } catch {
                return nil
            }
        }
    }
}
