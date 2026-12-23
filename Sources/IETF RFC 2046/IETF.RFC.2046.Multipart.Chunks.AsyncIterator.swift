#if Coder && !hasFeature(Embedded)
    public import Byte
    public import Either

    extension IETF.RFC.`2046`.Multipart.Chunks {
        public struct AsyncIterator {
            var base: Base.AsyncIterator
            var writer: IETF.RFC.`2046`.Multipart.Writer
        }
    }

    extension IETF.RFC.`2046`.Multipart.Chunks.AsyncIterator: AsyncIteratorProtocol {
        public mutating func next() async throws(IETF.RFC.`2046`.Multipart.Chunks<Base>.Failure) -> [Byte]? {
            try await next(isolation: nil)
        }

        public mutating func next(
            isolation actor: isolated (any Actor)?
        ) async throws(IETF.RFC.`2046`.Multipart.Chunks<Base>.Failure) -> [Byte]? {
            let event: IETF.RFC.`2046`.Multipart.Event?
            do throws(Base.Failure) {
                event = try await base.next(isolation: actor)
            } catch {
                throw .left(error)
            }
            guard let event else {
                guard writer.isClosed else { throw .right(.unclosed) }
                return nil
            }
            var bytes: [Byte] = []
            do throws(IETF.RFC.`2046`.Multipart.Writer.Error) {
                try writer.write(event, into: &bytes)
            } catch {
                throw .right(error)
            }
            return bytes
        }
    }
#endif
