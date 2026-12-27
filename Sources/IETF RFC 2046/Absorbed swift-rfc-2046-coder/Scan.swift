#if Coder
    import ASCII
    import Byte

    enum Scan {
    }

    extension Scan {
        static func append<Buffer: RangeReplaceableCollection<Byte>>(
            _ string: String,
            into buffer: inout Buffer
        ) {
            buffer.append(contentsOf: string.utf8.lazy.map(Byte.init(bitPattern:)))
        }

        static func append<Buffer: RangeReplaceableCollection<ASCII.Code>>(
            _ string: String,
            into buffer: inout Buffer
        ) {
            buffer.append(contentsOf: string.utf8.lazy.map { ASCII.Code($0) })
        }
    }
#endif
