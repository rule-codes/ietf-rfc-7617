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
        func `quotes and backslashes in the realm are written with a backslash before each`() throws {
            let challenge = try IETF.RFC.`7617`.Basic.Challenge(realm: #"say "hi" \ bye"#, charset: "UTF-8")
            #expect(challenge.rawValue == #"Basic realm="say \"hi\" \\ bye", charset="UTF-8""#)
        }

        @Test
        func `blanks around a parameter, empty parameters and unknown ones are passed over`() throws {
            let challenge = try IETF.RFC.`7617`.Basic.Challenge(
                "Basic \t title=x , , flag ,\trealm=\"a b\" \t, charset=utf-8 "
            )
            #expect(challenge.realm == "a b")
            #expect(challenge.charset == "utf-8")
        }

        @Test
        func `a lone quote is a value and an open quote takes the rest of the text`() throws {
            #expect(try IETF.RFC.`7617`.Basic.Challenge("Basic realm=\"").realm == "\"")
            #expect(try IETF.RFC.`7617`.Basic.Challenge("Basic realm=\"\"").realm.isEmpty)
            #expect(try IETF.RFC.`7617`.Basic.Challenge("Basic realm=\"a, charset=x").realm == "\"a, charset=x")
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

        @Test(arguments: [
            ("", IETF.RFC.`7617`.Basic.Error.empty),
            ("Basic", .invalidFormat("Basic", reason: "too short")),
            ("Basic ", .invalidFormat("Basic ", reason: "too short")),
            ("Basic  ", .invalidFormat("Basic  ", reason: "realm parameter is required")),
            ("Basic realm", .invalidFormat("Basic realm", reason: "realm parameter is required")),
            ("Basic caf\u{E9}", .invalidFormat("Basic caf\u{E9}", reason: "non-ASCII byte")),
            ("caf\u{E9}", .invalidFormat("caf\u{E9}", reason: "non-ASCII byte")),
        ])
        func `a challenge that cannot be read says why, as text and as bytes`(text: String, error: IETF.RFC.`7617`.Basic.Error) {
            #expect(throws: error) { try IETF.RFC.`7617`.Basic.Challenge(text) }
            #expect(throws: error) { try IETF.RFC.`7617`.Basic.Challenge(ascii: [Byte](utf8: text)) }
        }
    }
}
