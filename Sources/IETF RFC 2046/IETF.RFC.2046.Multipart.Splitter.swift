#if Coder
    import ASCII
    public import Byte

    extension IETF.RFC.`2046`.Multipart {
        @usableFromInline
        struct Splitter: Sendable {
            private let dash: [Byte]
            private let limits: Limits
            private let lineBreaks: LineBreaks
            @usableFromInline var buffer: [Byte] = []
            private var start = 0
            private var line = 0
            private var search = 0
            private var isLineStart = true
            private var parts: UInt = 0
            private var pending: [Step] = []
            private(set) var phase = Phase.preamble
            private(set) var isFinal = false

            init(boundary: String, limits: Limits, lineBreaks: LineBreaks = .any) {
                self.dash = [Byte](utf8: "--" + boundary)
                self.limits = limits
                self.lineBreaks = lineBreaks
            }
        }
    }

    extension IETF.RFC.`2046`.Multipart.Splitter {
        @inlinable
        mutating func append(_ bytes: some Swift::Collection<Byte>) {
            discardRead()
            buffer.append(contentsOf: bytes)
        }

        @usableFromInline
        mutating func discardRead() {
            if start == buffer.count {
                buffer.removeAll(keepingCapacity: true)
            } else {
                buffer.removeFirst(start)
            }
            line = max(0, line - start)
            search = max(0, search - start)
            start = 0
        }

        mutating func finish() {
            isFinal = true
        }

        mutating func next() throws(IETF.RFC.`2046`.Multipart.Reader.Error) -> Step? {
            if let step = pending.popLast() { return step }
            switch phase {
            case .preamble, .content: return try text()
            case .header: return try header()

            case .epilogue:
                guard start < buffer.count else { return nil }
                defer { start = buffer.count }
                return .epilogue(buffer[start...])

            case .torn: return nil
            }
        }
    }

    extension IETF.RFC.`2046`.Multipart.Splitter {
        private mutating func text() throws(IETF.RFC.`2046`.Multipart.Reader.Error) -> Step? {
            if isLineStart {
                let delimiter = try delimiter(at: start)
                switch delimiter {
                case .undecided: return nil

                case .absent:
                    isLineStart = false
                    search = start

                case .interior, .closing:
                    pass(delimiter, afterText: start..<start)
                    return try next()
                }
            }
            while let end = lineEnd(from: search) {
                search = end
                guard let next = lineStart(after: end) else { return piece(upTo: end) }
                let delimiter = try delimiter(at: next)
                switch delimiter {
                case .undecided: return piece(upTo: end)

                case .absent:
                    if isFinal, next == buffer.count { return piece(upTo: end) }
                    search = next

                case .interior, .closing:
                    pass(delimiter, afterText: start..<end)
                    return try self.next()
                }
            }
            search = buffer.count
            return piece(upTo: buffer.count)
        }

        private mutating func piece(upTo end: Int) -> Step? {
            guard start < end else { return nil }
            defer { start = end }
            return step(buffer[start..<end])
        }

        private func step(_ text: ArraySlice<Byte>) -> Step {
            phase == .preamble ? .preamble(text) : .content(text)
        }

        private mutating func pass(_ delimiter: Delimiter, afterText text: Range<Int>) {
            let preceding = text.isEmpty ? nil : step(buffer[text])
            let endsPart = phase != .preamble
            switch delimiter {
            case .interior(let next):
                parts += 1
                phase = .header
                (start, line, search) = (next, next, next)

            case .closing(let next):
                pending.append(.end)
                phase = .epilogue
                start = next

            case .absent, .undecided: break
            }
            if endsPart { pending.append(.partEnd) }
            if let preceding { pending.append(preceding) }
        }
    }

    extension IETF.RFC.`2046`.Multipart.Splitter {
        private mutating func header() throws(IETF.RFC.`2046`.Multipart.Reader.Error) -> Step? {
            guard parts <= limits.parts else { throw .partLimit }
            while true {
                let delimiter = lineBreaks == .crlf ? .absent : try delimiter(at: line)
                switch delimiter {
                case .undecided: return nil

                case .interior, .closing:
                    let block = buffer[start..<line]
                    pass(delimiter, afterText: line..<line)
                    return .header(block)

                case .absent: break
                }
                guard let end = lineEnd(from: max(search, line)) else {
                    search = buffer.count
                    guard UInt(search - start) <= limits.header else { throw .headerLimit }
                    guard isFinal else { return nil }
                    phase = .torn
                    return .header(buffer[start...])
                }
                search = end
                guard UInt(end - start) <= limits.header else { throw .headerLimit }
                guard let next = lineStart(after: end) else { return nil }
                if end == line {
                    defer {
                        start = next
                        isLineStart = true
                        phase = .content
                    }
                    return .header(buffer[start..<line])
                }
                line = next
            }
        }
    }

    extension IETF.RFC.`2046`.Multipart.Splitter {
        private func lineEnd(from index: Int) -> Int? {
            var from = index
            while let end = buffer[from...].firstIndex(where: { Self.isLineEnd($0) }) {
                if isLineEnd(at: end) { return end }
                from = end + 1
            }
            return nil
        }

        private func lineStart(after end: Int) -> Int? {
            let next = end + 1
            guard buffer[end] == ASCII.Code.cr.byte else { return next }
            guard next < buffer.count else { return isFinal ? next : nil }
            return buffer[next] == ASCII.Code.lf.byte ? next + 1 : next
        }

        private func delimiter(at index: Int) throws(IETF.RFC.`2046`.Multipart.Reader.Error) -> Delimiter {
            let shared = zip(buffer[index...], dash).prefix { $0 == $1 }.count
            guard shared == dash.count else {
                return index + shared == buffer.count && !isFinal ? .undecided : .absent
            }
            var end = index + shared
            let hyphens = buffer[end...].prefix(2).prefix { $0 == ASCII.Code.hyphen.byte }.count
            if hyphens == 1 {
                return buffer.index(after: end) == buffer.endIndex && !isFinal ? .undecided : .absent
            }
            end += hyphens
            end += buffer[end...].prefix { $0 == ASCII.Code.space.byte || $0 == ASCII.Code.htab.byte }.count
            guard UInt(end - index - dash.count) <= limits.header else { throw .headerLimit }
            var next = end
            if end < buffer.count {
                guard isLineEnd(at: end) else { return .absent }
                guard let start = lineStart(after: end) else { return .undecided }
                next = start
            } else if !isFinal {
                return .undecided
            }
            return hyphens == 0 ? .interior(next: next) : .closing(next: next)
        }

        private func isLineEnd(at index: Int) -> Bool {
            guard lineBreaks == .crlf else { return Self.isLineEnd(buffer[index]) }
            guard buffer[index] == ASCII.Code.cr.byte else { return false }
            let next = index + 1
            guard next < buffer.count else { return !isFinal }
            return buffer[next] == ASCII.Code.lf.byte
        }

        private static func isLineEnd(_ byte: Byte) -> Bool {
            byte == ASCII.Code.cr.byte || byte == ASCII.Code.lf.byte
        }
    }
#endif
