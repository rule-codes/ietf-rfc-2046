import Byte
public import IETF_RFC_2045

extension IETF.RFC.`2046` {

    public struct Multipart: Hashable, Sendable {

        public let subtype: Subtype

        public let parts: [BodyPart]

        public let boundary: Boundary

        public let preamble: String?

        public let epilogue: String?

        public let additionalParameters: [IETF.RFC.`2045`.Parameter.Name: String]

        public init(
            __unchecked _: Void,
            subtype: Subtype,
            parts: [BodyPart],
            boundary: Boundary,
            preamble: String?,
            epilogue: String?,
            additionalParameters: [IETF.RFC.`2045`.Parameter.Name: String]
        ) {
            self.subtype = subtype
            self.parts = parts
            self.boundary = boundary
            self.preamble = preamble
            self.epilogue = epilogue
            self.additionalParameters = additionalParameters
        }

        public init(
            subtype: Subtype,
            parts: [BodyPart],
            boundary: Boundary,
            preamble: String? = nil,
            epilogue: String? = nil,
            additionalParameters: [IETF.RFC.`2045`.Parameter.Name: String] = [:]
        ) throws(Error) {
            guard !parts.isEmpty else {
                throw IETF.RFC.`2046`.Multipart.Error.emptyParts
            }

            for (name, value) in additionalParameters {
                guard name != .boundary, Self.isRepresentableParameterValue(value) else {
                    throw IETF.RFC.`2046`.Multipart.Error.invalidParameterValue(
                        name: name.rawValue,
                        value: value
                    )
                }
            }

            self.init(
                __unchecked: (),
                subtype: subtype,
                parts: parts,
                boundary: boundary,
                preamble: preamble,
                epilogue: epilogue,
                additionalParameters: additionalParameters
            )
        }

        public init(
            subtype: Subtype,
            first: BodyPart,
            rest: [BodyPart],
            boundary: Boundary
        ) {
            var parts: [BodyPart] = []
            parts.reserveCapacity(1 &+ rest.count)
            parts.append(first)
            parts.append(contentsOf: rest)
            self.init(
                __unchecked: (),
                subtype: subtype,
                parts: parts,
                boundary: boundary,
                preamble: nil,
                epilogue: nil,
                additionalParameters: [:]
            )
        }
    }
}

extension IETF.RFC.`2046`.Multipart {

    static func isRepresentableParameterValue(_ value: String) -> Bool {
        value.utf8.allSatisfy { byte in
            (0x20...0x7E).contains(byte)
                && byte != UInt8(ascii: "\"")
                && byte != UInt8(ascii: "\\")
        }
    }

    public var transferEncoding: IETF.RFC.`2045`.ContentTransferEncoding {
        var holdsEightBit = [preamble, epilogue].contains { $0?.utf8.contains { $0 >= 0x80 } ?? false }
        for part in parts {
            switch part.transferEncoding {
            case .base64, .quotedPrintable: continue
            case .binary: return .binary

            case .sevenBit, .eightBit, nil:
                if part.content.bytes.contains(where: { $0.bitPattern >= 0x80 }) { holdsEightBit = true }
            }
        }
        return holdsEightBit ? .eightBit : .sevenBit
    }

    public var contentType: IETF.RFC.`2045`.ContentType {
        get throws(Error) {
            var parameters = additionalParameters
            parameters[.boundary] = boundary.description

            do throws(IETF.RFC.`2045`.ContentType.Error) {
                return try IETF.RFC.`2045`.ContentType(
                    type: "multipart",
                    subtype: subtype.description,
                    parameters: parameters
                )
            } catch {
                throw Error.invalidSubtype(subtype.description)
            }
        }
    }
}
