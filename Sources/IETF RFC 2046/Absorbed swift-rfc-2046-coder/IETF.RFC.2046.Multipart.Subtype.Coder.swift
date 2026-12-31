#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`2046`.Multipart.Subtype {
        public struct Coder<
            Input: Cursor.`Protocol`<Byte, Never>,
            Buffer: RangeReplaceableCollection<Byte>
        >: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`2046`.Multipart.Subtype.Coder {
        public typealias Output = IETF.RFC.`2046`.Multipart.Subtype

        public typealias Failure = IETF.RFC.`2046`.Multipart.Subtype.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            let bytes = input.take(while: { byte in
                let code = byte.bitPattern
                return code > 0x20 && code != 0x3B
            })
            do throws(Failure) {
                return try IETF.RFC.`2046`.Multipart.Subtype(ascii: bytes)
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(
            _ output: Output,
            into buffer: inout Buffer
        ) throws(Failure) {
            IETF.RFC.`2046`.Multipart.Subtype.serialize(output, into: &buffer)
        }
    }

    extension IETF.RFC.`2046`.Multipart.Subtype.Coder: Swift.Sendable where Input: Swift.Sendable, Buffer: Swift.Sendable {}
    extension IETF.RFC.`2046`.Multipart.Subtype.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`2046`.Multipart.Subtype.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
