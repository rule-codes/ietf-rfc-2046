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
                let digit = value & 0x0F
                return Byte(bitPattern: digit < 10 ? 0x30 + digit : 0x37 + digit)
            }

            let count = bytes.count + bytes.count { !isLiteral($0) } * 2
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

                lineLength += tokenLength
                if lineLength > 75 {
                    output.append(equals)
                    output.append(cr)
                    output.append(lf)
                    lineLength = tokenLength
                }

                if tokenLength == 1 {
                    output.append(byte)
                } else {
                    output.append(equals)
                    output.append(hexDigit(byte.bitPattern >> 4))
                    output.append(hexDigit(byte.bitPattern))
                }
            }
            return output
        }

        public static func decode(_ bytes: [Byte]) -> [Byte]? {
            let equals = ASCII.Code.equalsSign.byte
            let cr = ASCII.Code.cr.byte
            let lf = ASCII.Code.lf.byte

            func hexValue(_ byte: Byte) -> UInt8? {
                let code = byte.bitPattern
                switch code {
                case 0x30...0x39: return code &- 0x30
                case 0x41...0x46: return code &- 0x41 &+ 10
                case 0x61...0x66: return code &- 0x61 &+ 10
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
                        index += 3
                        continue
                    }
                    if next < bytes.endIndex, bytes[next] == lf {
                        index += 2
                        continue
                    }

                    guard next + 1 < bytes.endIndex,
                        let high = hexValue(bytes[next]),
                        let low = hexValue(bytes[next + 1])
                    else { return nil }
                    output.append(Byte(bitPattern: (high << 4) | low))
                    index += 3
                } else {
                    output.append(byte)
                    index += 1
                }
            }
            return output
        }
    }
#endif
