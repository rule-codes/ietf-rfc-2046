#if Coder
    import ASCII
    import Byte

    extension IETF.RFC.`2046`.Multipart {
        struct Split {
            private(set) var preamble: ArraySlice<Byte> = []
            private(set) var parts: [Part] = []
            private(set) var epilogue: ArraySlice<Byte> = []
            private(set) var isClosed = false

            init(_ bytes: [Byte], boundary: String) {
                var splitter = Splitter(boundary: boundary, limits: .none)
                splitter.buffer = bytes
                splitter.finish()
                do throws(Reader.Error) {
                    while let step = try splitter.next() { add(step) }
                } catch {
                    return
                }
                if epilogue.last == ASCII.Code.lf.byte { _ = epilogue.popLast() }
                if epilogue.last == ASCII.Code.cr.byte { _ = epilogue.popLast() }
            }
        }
    }

    extension IETF.RFC.`2046`.Multipart.Split {

        private mutating func add(_ step: IETF.RFC.`2046`.Multipart.Splitter.Step) {
            switch step {
            case .preamble(let bytes): preamble += bytes
            case .header(let bytes): parts.append(Part(header: bytes, content: []))

            case .content(let bytes):
                if var part = parts.popLast() {
                    part.content = bytes
                    parts.append(part)
                }

            case .partEnd: break
            case .end: isClosed = true
            case .epilogue(let bytes): epilogue += bytes
            }
        }
    }
#endif
