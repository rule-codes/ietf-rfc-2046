public import Byte
public import IETF_RFC_2045

extension IETF.RFC.`2046`.Entity {

    public subscript(name: String) -> [Byte]? {
        fields.first { $0.isNamed(name) }?.value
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

extension IETF.RFC.`2046`.Entity.Field {

    func isNamed(_ other: String) -> Bool {
        name.utf8.count == other.utf8.count
            && zip(name.utf8, other.utf8).allSatisfy { Self.lowercased($0) == Self.lowercased($1) }
    }

    private static func lowercased(_ unit: UInt8) -> UInt8 {
        (0x41...0x5A).contains(unit) ? unit + 0x20 : unit
    }
}
