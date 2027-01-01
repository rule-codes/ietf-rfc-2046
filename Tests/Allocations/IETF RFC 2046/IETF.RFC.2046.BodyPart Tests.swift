#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_2046
    import Testing

    extension Allocations {
        @Test
        func `IETF.RFC.2046.BodyPart.Content.init(_:) keeps the bytes of a string`() {
            // CEILING: the content keeps the bytes of the string.
            Self.record("IETF.RFC.`2046`.BodyPart.Content.init(_: some StringProtocol)", expected: 1) {
                Benchmark.consume(IETF.RFC.`2046`.BodyPart.Content("a"))
            }
        }

        @Test
        func `IETF.RFC.2046.BodyPart.Content.init(text:) keeps one array`() {
            let bytes = [Byte](utf8: "a\nb")
            // CEILING: the content keeps the canonical bytes of the text.
            Self.record("IETF.RFC.`2046`.BodyPart.Content.init(text:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`2046`.BodyPart.Content(text: bytes))
            }
        }

        @Test
        func `IETF.RFC.2046.BodyPart.init(contentType:text:) keeps its content`() {
            // CEILING: the body part keeps the bytes of its content.
            Self.record("IETF.RFC.`2046`.BodyPart.init(contentType:text:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`2046`.BodyPart(contentType: .textPlainUTF8, text: "a"))
            }
        }

        @Test
        func `IETF.RFC.2046.Boundary.random(using:) keeps one string`() {
            var generator = SystemRandomNumberGenerator()
            // CEILING: the boundary keeps its text, 41 characters.
            Self.record("IETF.RFC.`2046`.Boundary.random(using:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`2046`.Boundary.random(using: &generator))
            }
        }

        @Test
        func `IETF.RFC.2046.Multipart.init(subtype:first:rest:boundary:) keeps one array of parts`() {
            let part = IETF.RFC.`2046`.BodyPart(contentType: .textPlain, text: "a")
            let boundary = IETF.RFC.`2046`.Boundary.random()
            // CEILING: the multipart keeps the array of its parts.
            Self.record("IETF.RFC.`2046`.Multipart.init(subtype:first:rest:boundary:)", expected: 1) {
                Benchmark.consume(
                    IETF.RFC.`2046`.Multipart(subtype: .mixed, first: part, rest: [], boundary: boundary)
                )
            }
        }

        @Test
        func `IETF.RFC.2046.Multipart.alternative(textContent:htmlContent:) keeps two parts`() {
            // CEILING: the multipart keeps the array of its parts, the content of each and its
            // random boundary.
            Self.record("IETF.RFC.`2046`.Multipart.alternative(textContent:htmlContent:)", expected: 4) {
                Benchmark.consume(
                    IETF.RFC.`2046`.Multipart.alternative(textContent: "a", htmlContent: "a")
                )
            }
        }

        @Test
        func `IETF.RFC.2046.Multipart.serialize(_:into:) writes into the capacity it is given`() {
            guard let multipart = Self.multipart else { return }
            var buffer: [Byte] = []
            buffer.reserveCapacity(512)
            Self.record("IETF.RFC.`2046`.Multipart.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                IETF.RFC.`2046`.Multipart.serialize(multipart, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }
    }
#endif
