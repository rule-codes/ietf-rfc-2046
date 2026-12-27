#if Coder
    import ASCII
    import Byte

    struct Lines: Swift::Sequence, Swift::IteratorProtocol {
        private(set) var rest: ArraySlice<Byte>

        init(_ bytes: ArraySlice<Byte>) {
            self.rest = bytes
        }
    }

    extension Lines {
        mutating func next() -> ArraySlice<Byte>? {
            guard !rest.isEmpty else { return nil }
            guard let end = rest.firstIndex(where: { $0 == ASCII.Code.cr.byte || $0 == ASCII.Code.lf.byte }) else {
                defer { rest = [] }
                return rest
            }
            let line = rest[..<end]
            rest = rest[end...]
            if rest.popFirst() == ASCII.Code.cr.byte, rest.first == ASCII.Code.lf.byte { _ = rest.popFirst() }
            return line
        }
    }

    extension Lines {
        static func split(_ bytes: ArraySlice<Byte>) -> (header: ArraySlice<Byte>, content: ArraySlice<Byte>) {
            var lines = Lines(bytes)
            var blank = bytes
            while let line = lines.next(), !line.isEmpty { blank = lines.rest }
            return (bytes.dropLast(blank.count), lines.rest)
        }
    }
#endif
