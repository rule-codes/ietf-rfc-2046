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
                return .epilogue(bytes(from: start, to: buffer.count))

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

                case .line(let next, let isClosing):
                    pass(to: next, isClosing: isClosing, textEnd: start)
                    return try self.next()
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

                case .line(let next, let isClosing):
                    pass(to: next, isClosing: isClosing, textEnd: end)
                    return try self.next()
                }
            }
            search = buffer.count
            return piece(upTo: buffer.count)
        }

        private mutating func piece(upTo end: Int) -> Step? {
            guard start < end else { return nil }
            defer { start = end }
            return step(bytes(from: start, to: end))
        }

        private func step(_ text: ArraySlice<Byte>) -> Step {
            phase == .preamble ? .preamble(text) : .content(text)
        }

        private mutating func pass(to next: Int, isClosing: Bool, textEnd end: Int) {
            let preceding = start < end ? step(bytes(from: start, to: end)) : nil
            let endsPart = phase != .preamble
            if isClosing {
                pending.append(.end)
                phase = .epilogue
                start = next
            } else {
                parts += 1
                phase = .header
                (start, line, search) = (next, next, next)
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

                case .line(let next, let isClosing):
                    let block = bytes(from: start, to: line)
                    pass(to: next, isClosing: isClosing, textEnd: start)
                    return .header(block)

                case .absent: break
                }
                guard let end = lineEnd(from: max(search, line)) else {
                    search = buffer.count
                    let block = bytes(from: start, to: search)
                    guard UInt(block.count) <= limits.header else { throw .headerLimit }
                    guard isFinal else { return nil }
                    phase = .torn
                    return .header(block)
                }
                search = end
                guard UInt(bytes(from: start, to: end).count) <= limits.header else { throw .headerLimit }
                guard let next = lineStart(after: end) else { return nil }
                if end == line {
                    defer {
                        start = next
                        isLineStart = true
                        phase = .content
                    }
                    return .header(bytes(from: start, to: line))
                }
                line = next
            }
        }
    }

    extension IETF.RFC.`2046`.Multipart.Splitter {
        @inline(always)
        private func bytes(from start: Int, to end: Int) -> ArraySlice<Byte> {
            buffer[start..<end]
        }

        private func lineEnd(from index: Int) -> Int? {
            var from = index
            while let end = bytes(from: from, to: buffer.count).firstIndex(where: { Self.isLineEnd($0) }) {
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
            let rest = bytes(from: index, to: buffer.count)
            guard rest.starts(with: dash) else {
                return !isFinal && dash.starts(with: rest) ? .undecided : .absent
            }
            let suffix = rest.dropFirst(dash.count)
            let hyphens = suffix.prefix(2).prefix { $0 == ASCII.Code.hyphen.byte }.count
            if hyphens == 1 { return suffix.count == 1 && !isFinal ? .undecided : .absent }
            let padding = suffix.dropFirst(hyphens).prefix { $0 == ASCII.Code.space.byte || $0 == ASCII.Code.htab.byte }
            guard UInt(hyphens + padding.count) <= limits.header else { throw .headerLimit }
            var next = padding.endIndex
            if next < buffer.count {
                guard isLineEnd(at: next) else { return .absent }
                guard let start = lineStart(after: next) else { return .undecided }
                next = start
            } else if !isFinal {
                return .undecided
            }
            return .line(next: next, isClosing: hyphens == 2)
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
