#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_2046
    import Testing

    extension Allocations {
        @Test
        func `Multipart.init(binary:boundary:subtype:) reads a body of one part`() {
            guard let boundary = IETF.RFC.`2046`.Boundary(rawValue: "b") else { return }
            let bytes = [Byte](utf8: "--b\r\n\r\na\r\n--b--\r\n")
            Self.record("IETF.RFC.2046.Multipart.init(binary:boundary:subtype:)", expected: 9) {
                do throws(IETF.RFC.`2046`.Multipart.Error) {
                    Benchmark.consume(try IETF.RFC.`2046`.Multipart(binary: bytes, boundary: boundary))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }
    }
#endif
