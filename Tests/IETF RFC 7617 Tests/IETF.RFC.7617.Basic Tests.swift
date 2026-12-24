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
}
