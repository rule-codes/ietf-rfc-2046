#if Coder
    import Byte
    import IETF_RFC_2046
    import Testing

    @Suite
    struct `IETF.RFC.2046.Multipart.Writer Tests` {
        typealias Multipart = IETF.RFC.`2046`.Multipart

        static let events: [Multipart.Event] = [
            .fields([.init(name: "Content-Type", value: [Byte](utf8: "text/plain")), .init(name: "X-a", value: [])]),
            .content([Byte](utf8: "one ")[...]),
            .content([Byte](utf8: "two")[...]),
            .partEnd,
            .fields([]),
            .partEnd,
            .end,
        ]

        static let text =
            "--b\r\nContent-Type: text/plain\r\nX-a: \r\n\r\none two\r\n--b\r\n\r\n\r\n--b--\r\n"

        static func failure(_ events: [Multipart.Event]) throws -> Multipart.Writer.Error? {
            var writer = Multipart.Writer(boundary: try .init("b"))
            var bytes: [Byte] = []
            do throws(Multipart.Writer.Error) {
                for event in events { try writer.write(event, into: &bytes) }
                return nil
            } catch {
                return error
            }
        }
    }

    extension `IETF.RFC.2046.Multipart.Writer Tests` {

        @Test
        func `header, content in chunks and the closing boundary are written one after the other`() throws {
            var writer = Multipart.Writer(boundary: try .init("b"))
            var bytes: [Byte] = []
            for event in Self.events {
                #expect(!writer.isClosed)
                try writer.write(event, into: &bytes)
            }
            #expect(writer.isClosed)
            #expect(String(decoding: bytes, as: UTF8.self) == Self.text)
        }

        @Test
        func `written events are read back`() throws {
            let bytes = [Byte](utf8: Self.text)
            let (events, failure) = try `IETF.RFC.2046.Multipart.Reader Tests`.outcome([bytes[...]], boundary: "b")
            #expect(failure == nil)
            #expect(events.count == 6)
            #expect(events[0] == Self.events[0])
            #expect(events[1] == .content([Byte](utf8: "one two")[...]))
            #expect(Array(events[2...]) == Array(Self.events[3...]))
        }

        @Test
        func `event out of its place throws`() throws {
            #expect(try Self.failure([.content([])]) == .misplaced)
            #expect(try Self.failure([.partEnd]) == .misplaced)
            #expect(try Self.failure([.fields([]), .fields([])]) == .misplaced)
            #expect(try Self.failure([.fields([]), .end]) == .misplaced)
            #expect(try Self.failure([.end, .fields([])]) == .misplaced)
        }

        @Test
        func `field that would end its line or break its name throws`() throws {
            for field in [
                IETF.RFC.`2046`.Entity.Field(name: "a", value: [Byte](utf8: "1\r\nb: 2")),
                IETF.RFC.`2046`.Entity.Field(name: "a", value: [Byte](utf8: "1\n")),
            ] {
                #expect(try Self.failure([.fields([field])]) == .malformedField("a"))
            }
            #expect(try Self.failure([.fields([.init(name: "", value: [])])]) == .malformedField(""))
            #expect(try Self.failure([.fields([.init(name: "a:", value: [])])]) == .malformedField("a:"))
            #expect(try Self.failure([.fields([.init(name: "a b", value: [])])]) == .malformedField("a b"))
        }
    }
#endif
