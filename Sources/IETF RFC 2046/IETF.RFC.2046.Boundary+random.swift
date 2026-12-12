extension IETF.RFC.`2046`.Boundary {

    public static func random() -> Self {
        var generator = SystemRandomNumberGenerator()
        return random(using: &generator)
    }

    public static func random(
        using generator: inout some RandomNumberGenerator
    ) -> Self {
        var text = "----Part_"
        text.reserveCapacity(41)
        for _ in 0..<2 {
            var word = generator.next()
            for _ in 0..<8 {
                let octet = UInt8(truncatingIfNeeded: word)
                text.unicodeScalars.append(Self.digit(octet >> 4))
                text.unicodeScalars.append(Self.digit(octet & 0x0F))
                word >>= 8
            }
        }
        return Self(__unchecked: (), rawValue: text)
    }

    static func digit(_ value: UInt8) -> Unicode.Scalar {
        Unicode.Scalar(value < 10 ? 0x30 + value : 0x57 + value)
    }
}
