#if Coder && !hasFeature(Embedded)
    public import Byte
    public import Either

    extension IETF.RFC.`2046`.Multipart {

        public struct Chunks<Base: AsyncSequence> where Base.Element == IETF.RFC.`2046`.Multipart.Event {
            private let base: Base
            private let writer: Writer

            public init(_ base: Base, boundary: IETF.RFC.`2046`.Boundary) {
                self.base = base
                self.writer = Writer(boundary: boundary)
            }
        }
    }

    extension IETF.RFC.`2046`.Multipart.Chunks: Sendable where Base: Sendable {}

    extension IETF.RFC.`2046`.Multipart.Chunks: AsyncSequence {
        public typealias Element = [Byte]

        public typealias Failure = Either<Base.Failure, IETF.RFC.`2046`.Multipart.Writer.Error>

        public func makeAsyncIterator() -> AsyncIterator {
            AsyncIterator(base: base.makeAsyncIterator(), writer: writer)
        }
    }

    extension IETF.RFC.`2046`.Multipart.Chunks: Swift.Equatable where Base: Swift.Equatable {}
    extension IETF.RFC.`2046`.Multipart.Chunks: Swift.Hashable where Base: Swift.Hashable {}
#endif
