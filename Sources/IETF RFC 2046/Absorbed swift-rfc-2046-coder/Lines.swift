#if Coder
    import ASCII
    import Byte

    struct Lines: Swift::Sequence, Swift::IteratorProtocol {
        private var rest: ArraySlice<Byte>

        init(_ bytes: ArraySlice<Byte>) {
            self.rest = bytes
        }
    }

    extension Lines {
        mutating func next() -> ArraySlice<Byte>? {
            guard !rest.isEmpty else { return nil }
            let end = Self.end(in: rest)
            let line = rest[..<end]
            rest = rest[Self.next(after: end, in: rest)...]
            return line
        }
    }

    extension Lines {
        static func end(in bytes: ArraySlice<Byte>) -> Int {
            bytes.firstIndex { $0 == ASCII.Code.cr.byte || $0 == ASCII.Code.lf.byte } ?? bytes.endIndex
        }

        static func next(after end: Int, in bytes: ArraySlice<Byte>) -> Int {
            guard end < bytes.endIndex else { return end }
            let next = end + 1
            return bytes[end] == ASCII.Code.cr.byte && next < bytes.endIndex && bytes[next] == ASCII.Code.lf.byte
                ? next + 1 : next
        }
    }
#endif
