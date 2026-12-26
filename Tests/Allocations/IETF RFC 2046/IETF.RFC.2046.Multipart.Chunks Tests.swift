#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_2046
    import Testing

    extension Allocations {
        private struct Source: AsyncSequence, AsyncIteratorProtocol {
            var event: IETF.RFC.`2046`.Multipart.Event?

            func makeAsyncIterator() -> Self { self }

            mutating func next() async -> IETF.RFC.`2046`.Multipart.Event? {
                await next(isolation: nil)
            }

            mutating func next(
                isolation actor: isolated (any Actor)?
            ) async -> IETF.RFC.`2046`.Multipart.Event? {
                defer { event = nil }
                return event
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Multipart.Chunks.AsyncIterator.next() keeps the bytes of one event`() async {
            guard let boundary = IETF.RFC.`2046`.Boundary(rawValue: "b") else { return }
            let source = Source(event: .fields([]))
            let sequence = IETF.RFC.`2046`.Multipart.Chunks(source, boundary: boundary)
            await Self.record("IETF.RFC.2046.Multipart.Chunks.AsyncIterator.next()", expected: 1) {
                var chunks = sequence.makeAsyncIterator()
                do {
                    Benchmark.consume(try await chunks.next())
                } catch {}
            }
        }
    }
#endif
