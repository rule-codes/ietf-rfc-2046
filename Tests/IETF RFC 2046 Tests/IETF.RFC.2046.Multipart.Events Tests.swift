#if Coder
    import Byte
    import Either
    import IETF_RFC_2046
    import Testing

    @Suite
    struct `IETF.RFC.2046.Multipart.Events Tests` {
        typealias Multipart = IETF.RFC.`2046`.Multipart

        struct Broken: Swift.Error, Equatable {}

        struct Source<Element: Sendable>: AsyncSequence, AsyncIteratorProtocol, Sendable {
            var elements: ArraySlice<Element>
            var isBroken = false

            func makeAsyncIterator() -> Self { self }

            mutating func next() async throws(Broken) -> Element? {
                if let element = elements.popFirst() { return element }
                if isBroken { throw Broken() }
                return nil
            }
        }
    }

    extension `IETF.RFC.2046.Multipart.Events Tests` {

        @Test
        func `chunks of a source become events`() async throws {
            let bytes = [Byte](utf8: `IETF.RFC.2046.Multipart.Writer Tests`.text)
            let chunks = stride(from: 0, to: bytes.count, by: 5).map { bytes[$0..<min($0 + 5, bytes.count)] }
            var events: [Multipart.Event] = []
            for try await event in Multipart.Events(Source(elements: chunks[...]), boundary: try .init("b")) {
                `IETF.RFC.2046.Multipart.Reader Tests`.add(event, to: &events)
            }
            let whole = try `IETF.RFC.2046.Multipart.Reader Tests`.outcome([bytes[...]], boundary: "b")
            #expect(events == whole.events)
        }

        @Test
        func `error of the source and error of the reader are told apart`() async throws {
            let chunks = [[Byte](utf8: "--b\r\n\r\ntext")][...]
            var events = Multipart.Events(Source(elements: chunks, isBroken: true), boundary: try .init("b"))
                .makeAsyncIterator()
            #expect(try await events.next() == .fields([]))
            #expect(try await events.next() == .content([Byte](utf8: "text")[...]))
            await #expect(throws: Either<Broken, Multipart.Reader.Error>.left(Broken())) { try await events.next() }

            var unclosed = Multipart.Events(Source(elements: chunks), boundary: try .init("b")).makeAsyncIterator()
            _ = try await unclosed.next()
            _ = try await unclosed.next()
            await #expect(throws: Either<Broken, Multipart.Reader.Error>.right(.unclosed)) { try await unclosed.next() }
        }

        @Test
        func `limits reach the reader`() async throws {
            let source = Source(elements: [[Byte](utf8: "--b\r\naaaa: 1")][...])
            var events = Multipart.Events(source, boundary: try .init("b"), limits: .init(header: 4)).makeAsyncIterator()
            await #expect(throws: Either<Broken, Multipart.Reader.Error>.right(.headerLimit)) { try await events.next() }
        }
    }
#endif
