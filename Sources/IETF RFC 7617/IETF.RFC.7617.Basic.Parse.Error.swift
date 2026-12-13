@frozen public enum __RFC7617BasicParseError: Swift::Error, Sendable, Equatable {
    case expectedBasicPrefix
    case expectedSpace
    case emptyToken
}
