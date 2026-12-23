#if Coder && !hasFeature(Embedded)
    public import Either

    extension IETF.RFC.`2046`.Multipart.Events {
        public struct AsyncIterator {
            var base: Base.AsyncIterator
            var reader: IETF.RFC.`2046`.Multipart.Reader
        }
    }

    extension IETF.RFC.`2046`.Multipart.Events.AsyncIterator: AsyncIteratorProtocol {
        public mutating func next() async throws(IETF.RFC.`2046`.Multipart.Events<Base>.Failure) -> IETF.RFC.`2046`.Multipart.Event? {
            try await next(isolation: nil)
        }

        public mutating func next(
            isolation actor: isolated (any Actor)?
        ) async throws(IETF.RFC.`2046`.Multipart.Events<Base>.Failure) -> IETF.RFC.`2046`.Multipart.Event? {
            while true {
                do throws(IETF.RFC.`2046`.Multipart.Reader.Error) {
                    if let event = try reader.next() { return event }
                } catch {
                    throw .right(error)
                }
                guard !reader.isFinal else { return nil }
                let bytes: Base.Element?
                do throws(Base.Failure) {
                    bytes = try await base.next(isolation: actor)
                } catch {
                    throw .left(error)
                }
                if let bytes {
                    reader.append(bytes)
                } else {
                    reader.finish()
                }
            }
        }
    }
#endif
