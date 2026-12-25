#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_7617
    import Testing

    extension Allocations {
        static let credentials = "Basic dXNlcjpwYXNz"
        static let challenge = "Basic realm=\"site\""

        // CEILING: Parsing makes the ASCII codes, their Base64 part, the decoded bytes and the buffers of the
        //   Base64 decoder, each in one array.
        @Test
        func `IETF.RFC.7617.Basic.init(rawValue:) parses credentials`() {
            Self.record("IETF.RFC.`7617`.Basic.init(rawValue:)", expected: 6) {
                Benchmark.consume(IETF.RFC.`7617`.Basic(rawValue: Self.credentials))
            }
        }

        // CEILING: Parsing makes the ASCII codes, their Base64 part, the decoded bytes and the buffers of the
        //   Base64 decoder, each in one array.
        @Test
        func `IETF.RFC.7617.Basic.init(ascii:) parses credentials`() {
            let bytes = Self.credentials.utf8.map(Byte.init(bitPattern:))
            Self.record("IETF.RFC.`7617`.Basic.init(ascii:)", expected: 6) {
                do { Benchmark.consume(try IETF.RFC.`7617`.Basic(ascii: bytes)) } catch {}
            }
        }

        // CEILING: Parsing makes the ASCII codes, the parameter bytes and the parsed parameters in arrays.
        @Test
        func `IETF.RFC.7617.Basic.Challenge.init(ascii:) parses a challenge`() {
            let bytes = Self.challenge.utf8.map(Byte.init(bitPattern:))
            Self.record("IETF.RFC.`7617`.Basic.Challenge.init(ascii:)", expected: 5) {
                do { Benchmark.consume(try IETF.RFC.`7617`.Basic.Challenge(ascii: bytes)) } catch {}
            }
        }

        // CEILING: Parsing makes the ASCII codes, the parameter bytes and the parsed parameters in arrays.
        @Test
        func `IETF.RFC.7617.Basic.Challenge.init(rawValue:) parses a challenge`() {
            Self.record("IETF.RFC.`7617`.Basic.Challenge.init(rawValue:)", expected: 5) {
                Benchmark.consume(IETF.RFC.`7617`.Basic.Challenge(rawValue: Self.challenge))
            }
        }

        @Test
        func `IETF.RFC.7617.Basic.Challenge.serialize(_:into:) writes bytes without allocating`() throws {
            let challenge = try IETF.RFC.`7617`.Basic.Challenge(realm: "site", charset: "UTF-8")
            var buffer: [Byte] = []
            buffer.reserveCapacity(64)
            Self.record(
                "IETF.RFC.`7617`.Basic.Challenge.serialize(_: IETF.RFC.`7617`.Basic.Challenge, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                buffer.removeAll(keepingCapacity: true)
                IETF.RFC.`7617`.Basic.Challenge.serialize(challenge, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.7617.Basic.Challenge.serialize(_:into:) writes ASCII codes without allocating`() throws {
            let challenge = try IETF.RFC.`7617`.Basic.Challenge(realm: "site", charset: "UTF-8")
            var buffer: [ASCII.Code] = []
            buffer.reserveCapacity(64)
            Self.record(
                "IETF.RFC.`7617`.Basic.Challenge.serialize(_: IETF.RFC.`7617`.Basic.Challenge, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                buffer.removeAll(keepingCapacity: true)
                IETF.RFC.`7617`.Basic.Challenge.serialize(challenge, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }
    }
#endif
