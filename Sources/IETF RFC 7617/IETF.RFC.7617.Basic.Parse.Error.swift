@frozen public enum __RFC7617BasicParseError: Swift::Error, Sendable, Equatable {
    case expectedBasicPrefix
    case expectedSpace
    case emptyToken
}

@available(*, deprecated, renamed: "__RFC7617BasicParseError")
public typealias __RFC_7617_Basic_Parse_Error = __RFC7617BasicParseError
