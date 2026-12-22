#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII
    import Benchmark
    import Byte
    import IETF_RFC_2046
    import Testing

    extension Allocations {
        static let boundary = IETF.RFC.`2046`.Boundary(rawValue: "a") ?? .random()

        static let part = IETF.RFC.`2046`.BodyPart(headers: .init(), content: .init("a"))

        static let multipart: IETF.RFC.`2046`.Multipart? = {
            do throws(IETF.RFC.`2046`.Multipart.Error) {
                return try IETF.RFC.`2046`.Multipart(
                    subtype: .mixed,
                    parts: [part, part],
                    boundary: boundary,
                    preamble: "a",
                    epilogue: "a"
                )
            } catch {
                return nil
            }
        }()

        @Test
        func `IETF.RFC.2046.Boundary.random() keeps one string`() {
            Self.record("IETF.RFC.`2046`.Boundary.random()", expected: 1) { Benchmark.consume(IETF.RFC.`2046`.Boundary.random()) }
        }

        @Test
        func `IETF.RFC.2046.Multipart.mixed(parts:) keeps its random boundary`() {
            let parts = [Self.part]
            // CEILING: the multipart keeps the text of its random boundary, 41 characters.
            Self.record("IETF.RFC.`2046`.Multipart.mixed(parts:)", expected: 1) {
                do throws(IETF.RFC.`2046`.Multipart.Error) {
                    Benchmark.consume(try IETF.RFC.`2046`.Multipart.mixed(parts: parts))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.2046.Multipart.contentType keeps its parameters`() {
            // CEILING: the content type keeps the dictionary of its parameters.
            Self.record("IETF.RFC.`2046`.Multipart.contentType", expected: 1) {
                do throws(IETF.RFC.`2046`.Multipart.Error) {
                    Benchmark.consume(try Self.multipart?.contentType)
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.2046.BodyPart.init(binary:) keeps its content`() {
            let bytes = "\r\n\r\na".utf8.map(Byte.init(bitPattern:))
            // CEILING: the body part keeps the bytes of its content.
            Self.record("IETF.RFC.`2046`.BodyPart.init(binary:)", expected: 1) {
                do throws(IETF.RFC.`2046`.BodyPart.Error) {
                    Benchmark.consume(try IETF.RFC.`2046`.BodyPart(binary: bytes))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `[Byte].init(_:) fills one array from a BodyPart`() {
            // CEILING: the result is the array.
            Self.record("[Byte].init(_: IETF.RFC.`2046`.BodyPart)", expected: 1) {
                Benchmark.consume([Byte](Self.part))
            }
        }

        @Test
        func `[Byte].init(_:) fills one array from a Boundary`() {
            // CEILING: the result is the array.
            Self.record("[Byte].init(_: IETF.RFC.`2046`.Boundary)", expected: 1) {
                Benchmark.consume([Byte](Self.boundary))
            }
        }

        @Test
        func `[Byte].init(_:) fills one array from a Multipart`() {
            // CEILING: the result is the array.
            Self.record("[Byte].init(_: IETF.RFC.`2046`.Multipart)", expected: 1) {
                Benchmark.consume(Self.multipart.map { [Byte]($0) })
            }
        }

        @Test
        func `[Byte].init(_:) fills one array from a Multipart.Subtype`() {
            // CEILING: the result is the array.
            Self.record("[Byte].init(_: IETF.RFC.`2046`.Multipart.Subtype)", expected: 1) {
                Benchmark.consume([Byte](IETF.RFC.`2046`.Multipart.Subtype.mixed))
            }
        }

        @Test
        func `IETF.RFC.2046.Multipart.Subtype.serialize(_:into:) writes codes into the capacity it is given`() {
            var buffer: [ASCII.Code] = []
            buffer.reserveCapacity(64)
            Self.record(
                "IETF.RFC.`2046`.Multipart.Subtype.serialize(_: IETF.RFC.`2046`.Multipart.Subtype, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                buffer.removeAll(keepingCapacity: true)
                IETF.RFC.`2046`.Multipart.Subtype.serialize(.mixed, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.2046.Multipart.Subtype.serialize(_:into:) writes bytes into the capacity it is given`() {
            var buffer: [Byte] = []
            buffer.reserveCapacity(64)
            Self.record(
                "IETF.RFC.`2046`.Multipart.Subtype.serialize(_: IETF.RFC.`2046`.Multipart.Subtype, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                buffer.removeAll(keepingCapacity: true)
                IETF.RFC.`2046`.Multipart.Subtype.serialize(.mixed, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }
    }
#endif
