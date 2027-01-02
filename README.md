# ietf-rfc-2046

An independent implementation of IETF RFC 2046. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need to build, write or read a MIME multipart body, such as an email with alternatives and attachments or a form upload.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-2046", branch: "main")`
- `.product(name: "IETF RFC 2046", package: "ietf-rfc-2046")`
- `.product(name: "IETF RFC 2046 Foundation Integration", package: "ietf-rfc-2046")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 2046` (library)
- `IETF RFC 2046 Foundation Integration` (library)

## Traits

- `Coder`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_2046

- `IETF.RFC.2046` (enum)
- `IETF.RFC.2046.BodyPart` (struct)
- `IETF.RFC.2046.BodyPart.Coder` (struct)
- `IETF.RFC.2046.BodyPart.Coder.Failure` (typealias)
- `IETF.RFC.2046.BodyPart.Coder.Output` (typealias)
- `IETF.RFC.2046.BodyPart.Content` (struct)
- `IETF.RFC.2046.BodyPart.Error` (enum)
- `IETF.RFC.2046.BodyPart.Headers` (struct)
- `IETF.RFC.2046.BodyPart.Headers.Coder` (struct)
- `IETF.RFC.2046.BodyPart.Headers.Coder.Failure` (typealias)
- `IETF.RFC.2046.BodyPart.Headers.Coder.Output` (typealias)
- `IETF.RFC.2046.BodyPart.Headers.Error` (enum)
- `IETF.RFC.2046.Boundary` (struct)
- `IETF.RFC.2046.Boundary.Coder` (struct)
- `IETF.RFC.2046.Boundary.Coder.Failure` (typealias)
- `IETF.RFC.2046.Boundary.Coder.Output` (typealias)
- `IETF.RFC.2046.Boundary.Error` (enum)
- `IETF.RFC.2046.Boundary.Received` (struct)
- `IETF.RFC.2046.Entity` (struct)
- `IETF.RFC.2046.Entity.Body` (enum)
- `IETF.RFC.2046.Entity.Body.Multipart` (struct)
- `IETF.RFC.2046.Entity.Field` (struct)
- `IETF.RFC.2046.Multipart` (struct)
- `IETF.RFC.2046.Multipart.Chunks` (struct)
- `IETF.RFC.2046.Multipart.Chunks.AsyncIterator` (struct)
- `IETF.RFC.2046.Multipart.Chunks.Element` (typealias)
- `IETF.RFC.2046.Multipart.Chunks.Failure` (typealias)
- `IETF.RFC.2046.Multipart.Coder` (struct)
- `IETF.RFC.2046.Multipart.Coder.Failure` (typealias)
- `IETF.RFC.2046.Multipart.Coder.Output` (typealias)
- `IETF.RFC.2046.Multipart.Error` (enum)
- `IETF.RFC.2046.Multipart.Event` (enum)
- `IETF.RFC.2046.Multipart.Events` (struct)
- `IETF.RFC.2046.Multipart.Events.AsyncIterator` (struct)
- `IETF.RFC.2046.Multipart.Events.Element` (typealias)
- `IETF.RFC.2046.Multipart.Events.Failure` (typealias)
- `IETF.RFC.2046.Multipart.Limits` (struct)
- `IETF.RFC.2046.Multipart.LineBreaks` (enum)
- `IETF.RFC.2046.Multipart.Reader` (struct)
- `IETF.RFC.2046.Multipart.Reader.Error` (enum)
- `IETF.RFC.2046.Multipart.Subtype` (struct)
- `IETF.RFC.2046.Multipart.Subtype.Coder` (struct)
- `IETF.RFC.2046.Multipart.Subtype.Coder.Failure` (typealias)
- `IETF.RFC.2046.Multipart.Subtype.Coder.Output` (typealias)
- `IETF.RFC.2046.Multipart.Subtype.Error` (enum)
- `IETF.RFC.2046.Multipart.Writer` (struct)
- `IETF.RFC.2046.Multipart.Writer.Error` (enum)
- `IETF.RFC.2046.QuotedPrintable` (enum)

## Later documents

- Follows RFC 3676: Section 4 adds the optional format=flowed and DelSp parameters of text/plain; this package carries parameters unchanged and does not reflow text.
- Follows RFC 5147: Section 3 defines optional URI fragment identifiers for text/plain; this package does not resolve URI fragments.
- Follows RFC 6657: Sections 3 and 4 change how text subtypes may define a default charset but keep US-ASCII for text/plain; this package assigns no default charset to any other text type.
- Follows RFC 8098: Section 2.4 says where MDN header fields go when a message is split into message/partial fragments; this package neither splits nor reassembles such fragments.
