#if Coder
    import ASCII
    public import Byte

    extension IETF.RFC.`2046` {
        public enum QuotedPrintable {
        }
    }

    extension IETF.RFC.`2046`.QuotedPrintable {
        public static func encode(_ bytes: [Byte]) -> [Byte] {
            let equals = ASCII.Code.equalsSign.byte
            let cr = ASCII.Code.cr.byte
            let lf = ASCII.Code.lf.byte
            func isLiteral(_ byte: Byte) -> Bool {
                (33...126).contains(byte.bitPattern) && byte != equals
            }

            func hexDigit(_ value: UInt8) -> Byte {
                Byte(bitPattern: value < 10 ? 0x30 + value : 0x37 + value)
            }

            let count = bytes.reduce(0) { $0 + (isLiteral($1) ? 1 : 3) }
            var output: [Byte] = []
            output.reserveCapacity(count + count / 73 * 3)
            var lineLength = 0

            var index = bytes.startIndex
            while index < bytes.endIndex {
                let byte = bytes[index]
                index += 1
                if byte == cr, index < bytes.endIndex, bytes[index] == lf {
                    index += 1
                    output.append(cr)
                    output.append(lf)
                    lineLength = 0
                    continue
                }
                let tokenLength = isLiteral(byte) ? 1 : 3

                if lineLength + tokenLength > 75 {
                    output.append(equals)
                    output.append(cr)
                    output.append(lf)
                    lineLength = 0
                }

                if tokenLength == 1 {
                    output.append(byte)
                } else {
                    output.append(equals)
                    output.append(hexDigit(byte.bitPattern >> 4))
                    output.append(hexDigit(byte.bitPattern & 0x0F))
                }
                lineLength += tokenLength
            }
            return output
        }

        public static func decode(_ bytes: [Byte]) -> [Byte]? {
            let equals = ASCII.Code.equalsSign.byte
            let cr = ASCII.Code.cr.byte
            let lf = ASCII.Code.lf.byte

            func hexValue(_ byte: Byte) -> UInt8? {
                switch byte.bitPattern {
                case 0x30...0x39: return byte.bitPattern - 0x30
                case 0x41...0x46: return byte.bitPattern - 0x41 + 10
                case 0x61...0x66: return byte.bitPattern - 0x61 + 10
                default: return nil
                }
            }

            var output: [Byte] = []
            output.reserveCapacity(bytes.count)
            var index = bytes.startIndex

            while index < bytes.endIndex {
                let byte = bytes[index]
                if byte == equals {
                    let next = index + 1

                    if next < bytes.endIndex, bytes[next] == cr,
                        next + 1 < bytes.endIndex, bytes[next + 1] == lf
                    {
                        index = next + 2
                        continue
                    }
                    if next < bytes.endIndex, bytes[next] == lf {
                        index = next + 1
                        continue
                    }

                    guard next + 1 < bytes.endIndex,
                        let high = hexValue(bytes[next]),
                        let low = hexValue(bytes[next + 1])
                    else { return nil }
                    output.append(Byte(bitPattern: (high << 4) | low))
                    index = next + 2
                } else {
                    output.append(byte)
                    index += 1
                }
            }
            return output
        }
    }
#endif
