#if Coder
    import ASCII
    import Byte
    import IETF_RFC_2046
    import IETF_RFC_5322
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite(.hang)
    struct `Headers past ASCII Tests` {
        typealias Headers = IETF.RFC.`2046`.BodyPart.Headers

        static func headers(named name: String) -> Headers {
            Headers(custom: [.init(name: .init(__unchecked: (), rawValue: name), value: 1)])
        }

        static func codes(_ headers: Headers) -> [ASCII.Code] {
            var codes: [ASCII.Code] = []
            Headers.serialize(headers, into: &codes)
            return codes
        }
    }

    extension `Headers past ASCII Tests` {

        @Test
        func `the last ASCII code is written`() {
            #expect(Self.codes(Self.headers(named: "\u{7F}")).map(\.byte) == [Byte](utf8: "\u{7F}: 1\r\n"))
        }

        @Test
        func `an unchecked name past ASCII cannot be written as ASCII codes`() async {
            await #expect(processExitsWith: .failure) {
                _ = Self.codes(Self.headers(named: "\u{80}"))
            }
        }
    }
#endif
