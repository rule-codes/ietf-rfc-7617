import Binary
import Testing

@testable import IETF_RFC_7617

enum `Basic Challenge Quoting Tests` {}

extension `Basic Challenge Quoting Tests` {
    @Suite
    struct `Basic challenge quoting` {
        @Test
        func `a comma inside the quoted realm is part of the realm`() throws {
            let challenge = try IETF.RFC.`7617`.Basic.Challenge(#"Basic realm="api, v2", charset="UTF-8""#)
            #expect(challenge.realm == "api, v2")
            #expect(challenge.charset?.lowercased() == "utf-8")
        }

        @Test
        func `escaped quotes and backslashes in the realm are restored`() throws {
            let challenge = try IETF.RFC.`7617`.Basic.Challenge(#"Basic realm="say \"hi\" \\ bye""#)
            #expect(challenge.realm == #"say "hi" \ bye"#)
        }

        @Test
        func `a realm with an octet of 0x80 or more is rejected`() {
            var rejected = 0
            do throws(IETF.RFC.`7617`.Basic.Error) {
                _ = try IETF.RFC.`7617`.Basic.Challenge(realm: "caf\u{E9}")
            } catch {
                rejected += 1
            }
            let bytes: [Byte] = [Byte](utf8: "Basic realm=\"a") + [Byte(0xFF), Byte(0x22)]
            do throws(IETF.RFC.`7617`.Basic.Error) {
                _ = try IETF.RFC.`7617`.Basic.Challenge(ascii: bytes)
            } catch {
                rejected += 1
            }
            #expect(rejected == 2)
        }

        @Test
        func `a text too short for a challenge is rejected`() {
            var errors: [IETF.RFC.`7617`.Basic.Error] = []
            for text in ["", "Basic", "caf\u{E9}"] {
                do throws(IETF.RFC.`7617`.Basic.Error) {
                    _ = try IETF.RFC.`7617`.Basic.Challenge(text)
                } catch {
                    errors.append(error)
                }
            }
            #expect(
                errors == [
                    .empty,
                    .invalidFormat("Basic", reason: "too short"),
                    .invalidFormat("caf\u{E9}", reason: "non-ASCII byte"),
                ]
            )
        }
    }
}
