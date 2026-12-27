#if Coder
    import Byte
    import Either
    import IETF_RFC_2046
    import Testing

    @Suite
    struct `IETF.RFC.2046.Multipart.Chunks Tests` {
        typealias Multipart = IETF.RFC.`2046`.Multipart
        typealias Source = `IETF.RFC.2046.Multipart.Events Tests`.Source
        typealias Broken = `IETF.RFC.2046.Multipart.Events Tests`.Broken
    }

    extension `IETF.RFC.2046.Multipart.Chunks Tests` {

        @Test
        func `events of a source become the bytes of a body`() async throws {
            let events = `IETF.RFC.2046.Multipart.Writer Tests`.events
            var bytes: [Byte] = []
            var count = 0
            for try await chunk in Multipart.Chunks(Source(elements: events[...]), boundary: try .init("b")) {
                bytes += chunk
                count += 1
            }
            #expect(count == events.count)
            #expect(String(decoding: bytes, as: UTF8.self) == `IETF.RFC.2046.Multipart.Writer Tests`.text)
        }

        @Test
        func `error of the source, of an event and of a missing end are told apart`() async throws {
            for (events, isBroken, failure) in [
                ([], true, .left(Broken())), ([], false, .right(.unclosed)), ([.partEnd], false, .right(.misplaced)),
            ] as [([Multipart.Event], Bool, Either<Broken, Multipart.Writer.Error>)] {
                let source = Source(elements: events[...], isBroken: isBroken)
                var chunks = Multipart.Chunks(source, boundary: try .init("b")).makeAsyncIterator()
                await #expect(throws: failure) { try await chunks.next() }
            }
        }
    }

    extension `IETF.RFC.2046.Multipart.Chunks Tests` {
        @Test
        func `an iterator gives the bytes of one event at a time`() async throws {
            let events: [Multipart.Event] = [.fields([]), .partEnd, .end]
            var chunks = Multipart.Chunks(Source(elements: events[...]), boundary: try .init("b")).makeAsyncIterator()
            for text in ["--b\r\n\r\n", "\r\n", "--b--\r\n"] {
                #expect(try await chunks.next() == [Byte](utf8: text))
            }
            #expect(try await chunks.next() == nil)
        }
    }
#endif
