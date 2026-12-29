# ietf-rfc-7617

An independent implementation of IETF RFC 7617. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you send or check HTTP Basic credentials, or issue the challenge that asks for them.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-7617", branch: "main")`
- `.product(name: "IETF RFC 7617", package: "ietf-rfc-7617")`
- `.product(name: "IETF RFC 7617 Standard Library Integration", package: "ietf-rfc-7617")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 7617` (library)
- `IETF RFC 7617 Standard Library Integration` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_7617

- `IETF.RFC.7617` (enum)
- `IETF.RFC.7617.Basic` (struct)
- `IETF.RFC.7617.Basic.Challenge` (struct)
- `IETF.RFC.7617.Basic.Error` (enum)
- `IETF.RFC.7617.Parse` (enum)
