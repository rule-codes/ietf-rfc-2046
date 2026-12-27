#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_2046
    import Testing

    extension Allocations {
        @Test
        func `Multipart.Reader.init(boundary:limits:lineBreaks:) keeps the boundary as bytes`() {
            guard let boundary = IETF.RFC.`2046`.Boundary(rawValue: "b") else { return }
            Self.record("IETF.RFC.2046.Multipart.Reader.init(boundary:limits:lineBreaks:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`2046`.Multipart.Reader(boundary: boundary))
            }
        }

        @Test
        func `Multipart.Reader.init(received:limits:lineBreaks:) keeps the boundary as bytes`() {
            let boundary = IETF.RFC.`2046`.Boundary.Received("frontier")
            Self.record("IETF.RFC.2046.Multipart.Reader.init(received:limits:lineBreaks:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`2046`.Multipart.Reader(received: boundary))
            }
        }

        @Test
        func `Multipart.Reader.append(_:) keeps the bytes it is given`() {
            guard let boundary = IETF.RFC.`2046`.Boundary(rawValue: "b") else { return }
            let bytes = [Byte](utf8: "--b\r\n")
            var reader = IETF.RFC.`2046`.Multipart.Reader(boundary: boundary)
            Self.record("IETF.RFC.2046.Multipart.Reader.append(_:)", expected: 1) {
                reader.append(bytes)
            }
            Benchmark.consume(reader)
        }

        @Test
        func `Multipart.Reader.append(_:) allocates no more for bytes a user converts as it reads them`() {
            guard let boundary = IETF.RFC.`2046`.Boundary(rawValue: "b") else { return }
            let bytes = [UInt8](repeating: UInt8(ascii: "a"), count: 4096)
            var reader = IETF.RFC.`2046`.Multipart.Reader(boundary: boundary)
            Self.record("IETF.RFC.2046.Multipart.Reader.append(_:) converted", expected: 1) {
                reader.append(bytes.lazy.map(Byte.init(bitPattern:)))
            }
            Benchmark.consume(reader)
        }
    }
#endif
