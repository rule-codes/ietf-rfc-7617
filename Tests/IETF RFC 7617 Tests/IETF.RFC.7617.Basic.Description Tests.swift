import Testing

@testable import IETF_RFC_7617

@Suite struct `IETF.RFC.7617.Basic.Description Tests` {
    @Test func `credentials and a challenge describe themselves as their header value`() throws {
        let basic = try IETF.RFC.`7617`.Basic(userID: "user", password: "pa:ss")
        #expect(basic.description == "Basic dXNlcjpwYTpzcw==")
        let challenge = try IETF.RFC.`7617`.Basic.Challenge(realm: "api")
        #expect(challenge.description.hasPrefix("Basic realm=\"api\""))
    }

    @Test func `an escaped quote in an unquoted-looking parameter is kept`() throws {
        let challenge = try IETF.RFC.`7617`.Basic.Challenge(#"Basic realm=a\b"#)
        #expect(challenge.realm == #"a\b"#)
    }
}
