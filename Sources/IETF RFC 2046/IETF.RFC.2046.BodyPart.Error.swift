extension IETF.RFC.`2046`.BodyPart {

    public enum Error: Swift::Error, Equatable {

        case invalidHeaders(_ reason: String)

        case invalidTransferEncodedContent(_ reason: String)
    }
}

extension IETF.RFC.`2046`.BodyPart.Error: Swift.Hashable {}
