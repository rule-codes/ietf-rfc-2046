#if Coder && !hasFeature(Embedded)
    public import Byte
    public import Either

    extension IETF.RFC.`2046`.Multipart {

        public struct Events<Base: AsyncSequence> where Base.Element: Swift::Collection<Byte> {
            private let base: Base
            private let reader: Reader

            public init(
                _ base: Base,
                boundary: IETF.RFC.`2046`.Boundary,
                limits: Limits = .init()
            ) {
                self.base = base
                self.reader = Reader(boundary: boundary, limits: limits)
            }
        }
    }

    extension IETF.RFC.`2046`.Multipart.Events: Sendable where Base: Sendable {}

    extension IETF.RFC.`2046`.Multipart.Events: AsyncSequence {
        public typealias Element = IETF.RFC.`2046`.Multipart.Event

        public typealias Failure = Either<Base.Failure, IETF.RFC.`2046`.Multipart.Reader.Error>

        public func makeAsyncIterator() -> AsyncIterator {
            AsyncIterator(base: base.makeAsyncIterator(), reader: reader)
        }
    }
#endif
