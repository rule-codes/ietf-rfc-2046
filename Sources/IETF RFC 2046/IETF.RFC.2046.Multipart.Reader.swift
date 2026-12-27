#if Coder
    public import Byte

    extension IETF.RFC.`2046`.Multipart {

        public struct Reader: Sendable {
            @usableFromInline var splitter: Splitter
            private var failure: Reader.Error?

            public init(
                boundary: IETF.RFC.`2046`.Boundary,
                limits: Limits = .init(),
                lineBreaks: IETF.RFC.`2046`.Multipart.LineBreaks = .any
            ) {
                splitter = Splitter(
                    boundary: boundary.description,
                    limits: limits,
                    lineBreaks: lineBreaks
                )
            }

            public init(
                received boundary: IETF.RFC.`2046`.Boundary.Received,
                limits: Limits = .init(),
                lineBreaks: IETF.RFC.`2046`.Multipart.LineBreaks = .any
            ) {
                splitter = Splitter(
                    boundary: boundary.rawValue,
                    limits: limits,
                    lineBreaks: lineBreaks
                )
            }
        }
    }

    extension IETF.RFC.`2046`.Multipart.Reader {

        @inlinable
        public mutating func append(_ bytes: some Swift::Collection<Byte>) {
            splitter.append(bytes)
        }

        public mutating func finish() {
            splitter.finish()
        }

        public mutating func next() throws(Error) -> IETF.RFC.`2046`.Multipart.Event? {
            if let failure { throw failure }
            do throws(Error) {
                return try step()
            } catch {
                failure = error
                throw error
            }
        }

        var isFinal: Bool { splitter.isFinal }

        private mutating func step() throws(Error) -> IETF.RFC.`2046`.Multipart.Event? {
            while let step = try splitter.next() {
                switch step {
                case .preamble, .epilogue: continue

                case .header(let header):
                    guard splitter.phase != .torn else { throw .unclosed }
                    let (fields, malformed) = IETF.RFC.`2046`.Entity.fields(header)
                    if let malformed {
                        throw .malformedField(String(decoding: malformed, as: UTF8.self))
                    }
                    return .fields(fields)

                case .content(let bytes): return .content(bytes)
                case .partEnd: return .partEnd
                case .end: return .end
                }
            }
            guard !splitter.isFinal || splitter.phase == .epilogue else { throw .unclosed }
            return nil
        }
    }
#endif
