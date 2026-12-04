import Binary
import Testing

@testable import IETF_RFC_7617

extension `IETF.RFC.7617 Tests`.Test {

    @Test
    func `Basic authorizationHeaderValue equals serialization`() throws {

        let basic = try IETF.RFC.`7617`.Basic(userID: "Aladdin", password: "open sesame")
        #expect(basic.authorizationHeaderValue() == "Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ==")

        #expect(basic.authorizationHeaderValue() == String(basic))
    }
}
