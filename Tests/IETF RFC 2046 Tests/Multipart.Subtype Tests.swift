import IETF_RFC_2046
import Testing

@Suite
struct `Multipart.Subtype Tests` {
    typealias Subtype = IETF.RFC.`2046`.Multipart.Subtype

    @Test(arguments: ["é", "mixéd", "\u{212A}"])
    func `a subtype past ASCII is refused`(_ text: String) {
        #expect(throws: Subtype.Error.notASCII(text)) { try Subtype(text) }
        #expect(Subtype(rawValue: text) == nil)
    }

    @Test
    func `the last ASCII code is taken`() throws {
        #expect(try Subtype("\u{7F}").rawValue == "\u{7F}")
    }

    @Test
    func `each error says what is wrong`() {
        #expect(Subtype.Error.empty.description == "Multipart subtype cannot be empty")
        #expect(Subtype.Error.notASCII("é").description == "Multipart subtype 'é' contains a non-ASCII byte")
    }
}
