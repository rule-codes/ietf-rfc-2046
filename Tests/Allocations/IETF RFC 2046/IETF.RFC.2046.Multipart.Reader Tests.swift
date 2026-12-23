#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_2046
    import Testing

    extension Allocations {
        @Test
        func `Multipart.Reader.init(boundary:limits:) keeps the boundary as bytes`() {
            guard let boundary = IETF.RFC.`2046`.Boundary(rawValue: "b") else { return }
            Self.record("IETF.RFC.2046.Multipart.Reader.init(boundary:limits:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`2046`.Multipart.Reader(boundary: boundary))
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
    }
#endif
