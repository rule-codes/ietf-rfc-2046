#if Coder
    import Byte
    import IETF_RFC_2046
    import Testing

    @Suite
    struct `IETF.RFC.2046.Multipart.LineBreaks Tests` {
        typealias Multipart = IETF.RFC.`2046`.Multipart

        private func events(
            _ body: String,
            chunk: Int
        ) throws -> (content: [String], error: Multipart.Reader.Error?) {
            var reader = Multipart.Reader(
                boundary: try IETF.RFC.`2046`.Boundary("b"),
                lineBreaks: .crlf
            )
            let bytes = [Byte](utf8: body)
            var content: [[Byte]] = []
            var start = 0
            var error: Multipart.Reader.Error?
            do throws(Multipart.Reader.Error) {
                while true {
                    while let event = try reader.next() {
                        switch event {
                        case .fields: content.append([])
                        case .content(let piece): content[content.endIndex - 1].append(contentsOf: piece)
                        case .partEnd, .end: break
                        }
                    }
                    guard start < bytes.count else { break }
                    let end = min(start + chunk, bytes.count)
                    reader.append(bytes[start..<end])
                    start = end
                    if start == bytes.count { reader.finish() }
                }
            } catch let failure {
                error = failure
            }
            return (content.map { String(decoding: $0, as: UTF8.self) }, error)
        }

        @Test(arguments: [1, 2, 3, 7, 100])
        func `a lone carriage return or line feed is content`(chunk: Int) throws {
            let read = try events("--b\r\n\r\na\n--b\rb\r\r\n\r\n--b--\r\n", chunk: chunk)
            #expect(read.content == ["a\n--b\rb\r\r\n"])
            #expect(read.error == nil)
        }

        @Test(arguments: [1, 100])
        func `a delimiter that a line feed alone ends does not count`(chunk: Int) throws {
            let read = try events("--b\n\nx\n--b--\n", chunk: chunk)
            #expect(read.content == [])
            #expect(read.error == .unclosed)
        }

        @Test(arguments: [1, 100])
        func `a boundary line in place of a header line is a malformed field`(chunk: Int) throws {
            let read = try events("--b\r\n--b--\r\n\r\n", chunk: chunk)
            #expect(read.content == [])
            #expect(read.error == .malformedField("--b--"))
        }

        @Test(arguments: [1, 100])
        func `a body that ends with a carriage return is not closed`(chunk: Int) throws {
            let read = try events("--b\r\n\r\nx\r", chunk: chunk)
            #expect(read.content == ["x\r"])
            #expect(read.error == .unclosed)
        }
    }
#endif
