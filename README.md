# ietf-rfc-2046

Use this package when you need to build, write or read a MIME multipart body, such as an email with alternatives and attachments or a form upload.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-2046", branch: "main")`
- `.product(name: "IETF RFC 2046", package: "ietf-rfc-2046")`
- `.product(name: "IETF RFC 2046 Foundation Integration", package: "ietf-rfc-2046")`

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
