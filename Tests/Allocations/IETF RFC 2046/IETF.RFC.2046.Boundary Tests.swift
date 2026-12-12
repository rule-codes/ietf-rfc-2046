#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_2046
    import Testing

    extension Allocations {
        @Test
        func `IETF.RFC.2046.Boundary.random() keeps one string`() {
            Self.record("IETF.RFC.`2046`.Boundary.random()", expected: 1) { Benchmark.consume(IETF.RFC.`2046`.Boundary.random()) }
        }
    }
#endif
