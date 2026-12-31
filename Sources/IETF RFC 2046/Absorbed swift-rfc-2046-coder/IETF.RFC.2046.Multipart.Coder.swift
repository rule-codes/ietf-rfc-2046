#if Coder
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`2046`.Multipart {
        public struct Coder<
            Input: Cursor.`Protocol`<Byte, Never>,
            Buffer: RangeReplaceableCollection<Byte>
        >: Coding {
            public let boundary: IETF.RFC.`2046`.Boundary

            public let subtype: IETF.RFC.`2046`.Multipart.Subtype

            public init(
                boundary: IETF.RFC.`2046`.Boundary,
                subtype: IETF.RFC.`2046`.Multipart.Subtype = .mixed
            ) {
                self.boundary = boundary
                self.subtype = subtype
            }
        }

        public static func coder(
            boundary: IETF.RFC.`2046`.Boundary,
            subtype: IETF.RFC.`2046`.Multipart.Subtype = .mixed
        ) -> Coder<ArraySlice<Byte>, [Byte]> {
            .init(boundary: boundary, subtype: subtype)
        }
    }

    extension IETF.RFC.`2046`.Multipart.Coder {
        public typealias Output = IETF.RFC.`2046`.Multipart

        public typealias Failure = IETF.RFC.`2046`.Multipart.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            let bytes = input.take(while: { _ in true })
            do throws(Failure) {
                return try IETF.RFC.`2046`.Multipart(
                    binary: bytes,
                    boundary: boundary,
                    subtype: subtype
                )
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(
            _ output: Output,
            into buffer: inout Buffer
        ) throws(Failure) {
            IETF.RFC.`2046`.Multipart.serialize(output, into: &buffer)
        }
    }

    extension IETF.RFC.`2046`.Multipart.Coder: Swift.Sendable where Input: Swift.Sendable, Buffer: Swift.Sendable {}
    extension IETF.RFC.`2046`.Multipart.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`2046`.Multipart.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
