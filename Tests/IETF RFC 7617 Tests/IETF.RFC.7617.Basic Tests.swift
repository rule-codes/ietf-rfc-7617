import Binary
import IETF_RFC_7617
import Testing

extension `IETF.RFC.7617.Basic Tests` {
    @Suite struct Whitespace {
        @Test func `several spaces may follow the scheme, but none may stand inside the credentials`() throws {
            let spaced = try #require(IETF.RFC.`7617`.Basic(rawValue: "Basic   dXNlcjpwYXNz"))

            #expect(spaced == IETF.RFC.`7617`.Basic(rawValue: "Basic dXNlcjpwYXNz"))
            #expect(IETF.RFC.`7617`.Basic(rawValue: "Basic dXNl cjpwYXNz") == nil)
        }
    }

    @Suite struct Refusal {
        @Test(arguments: [
            ("", IETF.RFC.`7617`.Basic.Error.empty),
            ("Basic", .invalidFormat("Basic", reason: "too short")),
            ("Basic ", .invalidFormat("Basic ", reason: "too short")),
            ("Basic  ", .invalidFormat("Basic  ", reason: "missing credentials")),
            ("Basic caf\u{E9}", .invalidFormat("Basic caf\u{E9}", reason: "non-ASCII byte")),
        ])
        func `credentials that cannot be read say why, as text and as bytes`(text: String, error: IETF.RFC.`7617`.Basic.Error) {
            #expect(throws: error) { try IETF.RFC.`7617`.Basic(text) }
            #expect(throws: error) { try IETF.RFC.`7617`.Basic(ascii: [Byte](utf8: text)) }
        }
    }

    @Suite struct Unchecked {
        @Test func `credentials made without the check equal those that passed it`() throws {
            let unchecked = IETF.RFC.`7617`.Basic(unchecked: "Aladdin", password: "open:sesame")

            #expect(try unchecked == IETF.RFC.`7617`.Basic(userID: "Aladdin", password: "open:sesame"))
            #expect(try IETF.RFC.`7617`.Basic(unchecked.authorizationHeaderValue()) == unchecked)
        }
    }
}
