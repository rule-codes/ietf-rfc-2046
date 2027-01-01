import IETF_RFC_2045

extension IETF.RFC.`2046`.Multipart {

    public static func alternative(
        textContent: some StringProtocol,
        htmlContent: some StringProtocol
    ) -> Self {
        Self(
            __unchecked: (),
            subtype: .alternative,
            parts: [
                .init(contentType: .textPlainUTF8, text: textContent),
                .init(contentType: .textHTMLUTF8, text: htmlContent),
            ],
            boundary: .random(),
            preamble: nil,
            epilogue: nil,
            additionalParameters: [:]
        )
    }

    public static func mixed(
        parts: [IETF.RFC.`2046`.BodyPart]
    ) throws(Error) -> Self {
        try Self(
            subtype: .mixed,
            parts: parts,
            boundary: .random()
        )
    }
}
