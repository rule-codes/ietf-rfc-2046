#if Coder
    import Byte
    import IETF_RFC_2046
    import Testing

    @Suite
    struct `IETF.RFC.2046.Multipart.Reader Tests` {
        typealias Multipart = IETF.RFC.`2046`.Multipart

        static let mixed = """
            This is the preamble.  It is to be ignored, though it
            is a handy place for composition agents to include an
            explanatory note to non-MIME conformant readers.

            --simple boundary

            This is implicitly typed plain US-ASCII text.
            It does NOT end with a linebreak.
            --simple boundary
            Content-type: text/plain; charset=us-ascii

            This is explicitly typed plain US-ASCII text.
            It DOES end with a linebreak.

            --simple boundary--

            This is the epilogue.  It is also to be ignored.

            """

        static let alternative = """
            --boundary42
            Content-Type: text/plain; charset=us-ascii

               ... plain text version of message goes here ...

            --boundary42
            Content-Type: text/enriched

               ... RFC 1896 text/enriched version of same message
                   goes here ...

            --boundary42
            Content-Type: application/x-whatever

               ... fanciest version of same message goes here ...

            --boundary42--

            """

        static let digest = """
            ------ main boundary ----

              ...Introductory text or table of contents...

            ------ main boundary ----
            Content-Type: multipart/digest;
                          boundary="---- next message ----"

            ------ next message ----

            From: someone-else
            Date: Fri, 26 Mar 1993 11:13:32 +0200
            Subject: my opinion

              ...body goes here ...

            ------ next message ----

            From: someone-else-again
            Date: Fri, 26 Mar 1993 10:07:13 -0500
            Subject: my different opinion

              ... another body goes here ...

            ------ next message ------

            ------ main boundary ------

            """

        static func wire(_ text: String) -> [Byte] {
            [Byte](utf8: text.split(separator: "\n", omittingEmptySubsequences: false).joined(separator: "\r\n"))
        }

        static func outcome(
            _ pieces: [ArraySlice<Byte>],
            boundary: String,
            limits: Multipart.Limits = .init()
        ) throws -> (events: [Multipart.Event], failure: Multipart.Reader.Error?) {
            var reader = Multipart.Reader(boundary: try .init(boundary), limits: limits)
            var events: [Multipart.Event] = []
            do throws(Multipart.Reader.Error) {
                for piece in pieces {
                    reader.append(piece)
                    while let event = try reader.next() { add(event, to: &events) }
                }
                reader.finish()
                while let event = try reader.next() { add(event, to: &events) }
                return (events, nil)
            } catch {
                return (events, error)
            }
        }

        static func add(_ event: Multipart.Event, to events: inout [Multipart.Event]) {
            if case .content(let bytes) = event, case .content(let before)? = events.last {
                events[events.index(before: events.endIndex)] = .content(before + bytes)
            } else {
                events.append(event)
            }
        }

        static func texts(_ events: [Multipart.Event]) -> [String] {
            events.map { event in
                switch event {
                case .fields(let fields):
                    "fields " + fields.map { $0.name + "=" + String(decoding: $0.value, as: UTF8.self) }.joined(separator: "|")

                case .content(let bytes): "content " + String(decoding: bytes, as: UTF8.self)
                case .partEnd: "part end"
                case .end: "end"
                }
            }
        }

        static func texts(_ body: String, boundary: String = "b") throws -> [String] {
            let bytes = [Byte](utf8: body)
            let (events, failure) = try outcome([bytes[...]], boundary: boundary)
            #expect(failure == nil)
            return texts(events)
        }

        static func failure(
            _ body: String,
            limits: Multipart.Limits = .init()
        ) throws -> Multipart.Reader.Error? {
            let bytes = [Byte](utf8: body)
            let whole = try outcome([bytes[...]], boundary: "b", limits: limits)
            for cut in bytes.indices {
                let halves = try outcome([bytes[..<cut], bytes[cut...]], boundary: "b", limits: limits)
                #expect(halves.failure == whole.failure)
            }
            let single = try outcome(bytes.indices.map { bytes[$0...$0] }, boundary: "b", limits: limits)
            #expect(single.failure == whole.failure)
            return whole.failure
        }
    }

    extension `IETF.RFC.2046.Multipart.Reader Tests` {

        @Test
        func `example of section 5 1 1 gives two parts without the text around them`() throws {
            let (events, failure) = try Self.outcome([Self.wire(Self.mixed)[...]], boundary: "simple boundary")
            #expect(failure == nil)
            #expect(
                Self.texts(events) == [
                    "fields ",
                    "content This is implicitly typed plain US-ASCII text.\r\nIt does NOT end with a linebreak.",
                    "part end",
                    "fields Content-type=text/plain; charset=us-ascii",
                    "content This is explicitly typed plain US-ASCII text.\r\nIt DOES end with a linebreak.\r\n",
                    "part end",
                    "end",
                ]
            )
        }

        @Test(arguments: [
            (mixed, "simple boundary", 7), (alternative, "boundary42", 10), (digest, "---- main boundary ----", 7),
        ])
        func `body gives the same events wherever it is cut`(_ text: String, boundary: String, count: Int) throws {
            for bytes in [Self.wire(text), [Byte](utf8: text)] {
                let whole = try Self.outcome([bytes[...]], boundary: boundary)
                #expect(whole.failure == nil)
                #expect(whole.events.count == count)
                for cut in bytes.indices {
                    let halves = try Self.outcome([bytes[..<cut], bytes[cut...]], boundary: boundary)
                    #expect(halves.failure == nil)
                    #expect(halves.events == whole.events)
                }
                let single = try Self.outcome(bytes.indices.map { bytes[$0...$0] }, boundary: boundary)
                #expect(single.failure == nil)
                #expect(single.events == whole.events)
            }
        }

        @Test
        func `inner multipart of the digest example is read from the content of its part`() throws {
            let (events, _) = try Self.outcome([Self.wire(Self.digest)[...]], boundary: "---- main boundary ----")
            guard case .content(let inner) = events[4] else {
                Issue.record("expected the content of the second part")
                return
            }
            let (messages, failure) = try Self.outcome([inner], boundary: "---- next message ----")
            #expect(failure == nil)
            #expect(messages.count == 7)
            #expect(messages.first == .fields([]))
        }

        @Test
        func `fields keep their order, their names and values that no type reads`() throws {
            let body = "--b\r\nx-B: 2\r\nContent-Type: ???\r\nX-a:1\r\n \tfolded \r\nx-B:\r\n\r\n--b--"
            #expect(
                try Self.texts(body) == ["fields x-B=2|Content-Type=???|X-a=1 \tfolded|x-B=", "part end", "end"]
            )
        }

        @Test
        func `content is given before any transfer decoding`() throws {
            let body = "--b\r\nContent-Transfer-Encoding: base64\r\n\r\nSGk=\r\n--b--"
            #expect(
                try Self.texts(body) == ["fields Content-Transfer-Encoding=base64", "content SGk=", "part end", "end"]
            )
        }

        @Test
        func `white space can follow a boundary, and any other text makes it content`() throws {
            #expect(
                try Self.texts("--b \t\r\n\r\n--bx\r\n--b-\r\n --b\r\n--b- -\r\n--b-- \t\r\nrest")
                    == ["fields ", "content --bx\r\n--b-\r\n --b\r\n--b- -", "part end", "end"]
            )
        }

        @Test
        func `part without fields or without content is a part`() throws {
            #expect(
                try Self.texts("--b\r\n--b\r\na: 1\r\n--b\r\n\r\n--b\r\n\r\n\r\n--b--")
                    == [
                        "fields ", "part end", "fields a=1", "part end", "fields ", "part end", "fields ",
                        "part end", "end",
                    ]
            )
            #expect(try Self.texts("--b--") == ["end"])
        }

        @Test
        func `lone line ends and line ends before a boundary stay content`() throws {
            #expect(try Self.texts("--b\n\na\rb\n\r\n\r\n--b--") == ["fields ", "content a\rb\n\r\n", "part end", "end"])
        }

        @Test
        func `body without a closing boundary throws after the content it holds`() throws {
            for body in ["", "text", "--b", "--b\r\n", "--b\r\na: 1", "--b\r\n\r\ntext\r\n", "--b\r\n\r\ntext\r\n--b-"] {
                #expect(try Self.failure(body) == .unclosed)
            }
            let bytes = [Byte](utf8: "--b\r\n\r\ntext\r\n--")
            #expect(Self.texts(try Self.outcome([bytes[...]], boundary: "b").events) == ["fields ", "content text\r\n--"])
        }

        @Test
        func `malformed field throws with its line`() throws {
            #expect(try Self.failure("--b\r\na: 1\r\nno colon\r\n\r\n--b--") == .malformedField("no colon"))
            #expect(try Self.failure("--b\r\n: 1\r\n\r\n--b--") == .malformedField(": 1"))
            #expect(try Self.failure("--b\r\n a: 1\r\n\r\n--b--") == .malformedField(" a: 1"))
            #expect(try Self.failure("--b\r\na : 1\r\n\r\n--b--") == .malformedField("a : 1"))
        }

        @Test
        func `limit on a header block counts its lines and holds before the block ends`() throws {
            let body = "--b\r\na: 1\r\nb: 2\r\n\r\ncontent\r\n--b--"
            #expect(try Self.failure(body, limits: .init(header: 12)) == nil)
            #expect(try Self.failure(body, limits: .init(header: 11)) == .headerLimit)
            #expect(try Self.failure("--b\r\naaaaaaaaaaaa", limits: .init(header: 11)) == .headerLimit)
            #expect(try Self.failure("--b" + String(repeating: " ", count: 12), limits: .init(header: 11)) == .headerLimit)
        }

        @Test
        func `limit on parts throws at the first part above it`() throws {
            let body = "--b\r\n\r\n1\r\n--b\r\n\r\n2\r\n--b--"
            #expect(try Self.failure(body, limits: .init(parts: 2)) == nil)
            #expect(try Self.failure(body, limits: .init(parts: 1)) == .partLimit)
            let bytes = [Byte](utf8: body)
            let (events, _) = try Self.outcome([bytes[...]], boundary: "b", limits: .init(parts: 1))
            #expect(Self.texts(events) == ["fields ", "content 1", "part end"])
        }

        @Test
        func `failure is thrown again by each later call`() throws {
            var reader = Multipart.Reader(boundary: try .init("b"))
            reader.finish()
            #expect(throws: Multipart.Reader.Error.unclosed) { try reader.next() }
            #expect(throws: Multipart.Reader.Error.unclosed) { try reader.next() }
        }

        @Test
        func `part far larger than the limits is given in pieces no larger than a chunk and a held line`() throws {
            let chunk = [Byte](utf8: String(repeating: "\r\n--b0", count: 171) + "\r\n--")
            var reader = Multipart.Reader(boundary: try .init("boundary"), limits: .init(header: 64, parts: 1))
            reader.append([Byte](utf8: "--boundary\r\n\r\n"))
            var total = 0
            var largest = 0
            for _ in 0..<1024 {
                reader.append(chunk)
                while let event = try reader.next() {
                    if case .content(let bytes) = event {
                        total += bytes.count
                        largest = max(largest, bytes.count)
                    }
                }
            }
            reader.append([Byte](utf8: "\r\n--boundary--"))
            reader.finish()
            var last: Multipart.Event?
            while let event = try reader.next() {
                if case .content(let bytes) = event { total += bytes.count }
                last = event
            }
            #expect(last == .end)
            #expect(total == 1024 * chunk.count)
            #expect(largest <= chunk.count + 80)
        }
    }

    extension `IETF.RFC.2046.Multipart.Reader Tests` {
        @Test
        func `content before a line end that can still become a boundary is given at once`() throws {
            for held in ["\r", "\r\n", "\r\n-", "\r\n--b", "\r\n--b-", "\r\n--b \r"] {
                var reader = Multipart.Reader(boundary: try .init("b"))
                reader.append([Byte](utf8: "--b\r\n\r\ntext" + held))
                #expect(try reader.next() == .fields([]))
                #expect(try reader.next() == .content([Byte](utf8: "text")[...]))
                #expect(try reader.next() == nil)
            }
        }

        @Test
        func `a line end that nothing follows is not content`() throws {
            for end in ["\r", "\n", "\r\n"] {
                let bytes = [Byte](utf8: "--b\r\n\r\ntext" + end)
                let (events, failure) = try Self.outcome([bytes[...]], boundary: "b")
                #expect(Self.texts(events) == ["fields ", "content text"])
                #expect(failure == .unclosed)
            }
        }

        @Test
        func `limit on a header block holds for a line that has not ended and for the space after a boundary`() throws {
            for (text, isWithin) in [("a: 1", true), ("a: 12", false)] {
                var reader = Multipart.Reader(boundary: try .init("b"), limits: .init(header: 4))
                reader.append([Byte](utf8: "--b\r\n" + text))
                if isWithin {
                    #expect(try reader.next() == nil)
                } else {
                    #expect(throws: Multipart.Reader.Error.headerLimit) { try reader.next() }
                }
            }
            #expect(try Self.failure("--b    \r\n\r\n\r\n--b--", limits: .init(header: 4)) == nil)
            #expect(try Self.failure("--b     \r\n\r\n\r\n--b--", limits: .init(header: 4)) == .headerLimit)
            #expect(try Self.failure("--b\r\n\r\n\r\n--b--  ", limits: .init(header: 4)) == nil)
            #expect(try Self.failure("--b\r\n\r\n\r\n--b--   ", limits: .init(header: 4)) == .headerLimit)
        }

        @Test
        func `A received boundary that RFC 2046 does not allow still delimits`() throws {
            var reader = Multipart.Reader(received: .init("a*b"))
            #expect(IETF.RFC.`2046`.Boundary(rawValue: "a*b") == nil)
            reader.append("--a*b\r\n\r\nbody\r\n--a*b--\r\n".utf8.lazy.map(Byte.init(bitPattern:)))
            reader.finish()
            var content: [Byte] = []
            while let event = try reader.next() {
                if case .content(let bytes) = event { content += bytes }
            }
            #expect(content == "body".utf8.map(Byte.init(bitPattern:)))
        }
    }
#endif
