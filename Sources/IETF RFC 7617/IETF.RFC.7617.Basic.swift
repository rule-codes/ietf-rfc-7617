public import ASCII
public import Binary
internal import IETF_RFC_4648
internal import INCITS_4

extension IETF.RFC.`7617` {

    @frozen public struct Basic {

        public let userID: String

        public let password: String

        private init(__unchecked: Void, userID: String, password: String) {
            self.userID = userID
            self.password = password
        }

        public init(userID: String, password: String) throws(Error) {

            guard !userID.utf8.contains(0x3A) else {
                throw Error.invalidUserID(userID, reason: "user-id cannot contain colon")
            }

            self.init(__unchecked: (), userID: userID, password: password)
        }
    }
}

extension Array where Element == ASCII::ASCII.Code {

    static let basic: Self = [.B, .a, .s, .i, .c]

    static let basicLower: Self = [.b, .a, .s, .i, .c]
}

extension IETF.RFC.`7617`.Basic: ASCII.Parseable {

    public init(_ string: some StringProtocol) throws(Error) {
        let text = String(string)
        guard text.utf8.count > 6 else {
            if text.isEmpty { throw Error.empty }
            throw Error.invalidFormat(text, reason: "too short")
        }
        try self.init(ascii: text.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    @inlinable
    public init<Bytes: Swift::Collection>(
        ascii bytes: Bytes
    ) throws(Error)
    where Bytes.Element == Byte {

        guard bytes.count > 6 else {
            if bytes.isEmpty {
                throw Error.empty
            }
            throw Error.invalidFormat(String(decoding: bytes, as: UTF8.self), reason: "too short")
        }

        let asciiBytes: [ASCII.Code]
        do throws(ASCII.Code.Error) {
            asciiBytes = try bytes.map { byte throws(ASCII.Code.Error) in try ASCII.Code(byte) }
        } catch {
            throw Error.invalidFormat(
                String(decoding: bytes, as: UTF8.self),
                reason: "non-ASCII byte"
            )
        }
        try self.init(codes: asciiBytes)
    }

    @usableFromInline
    init(codes asciiBytes: [ASCII.Code]) throws(Error) {
        var iterator = asciiBytes.makeIterator()

        guard let b0 = iterator.next(), b0.lowercased() == ASCII.Code.b,
            let b1 = iterator.next(), b1.lowercased() == ASCII.Code.a,
            let b2 = iterator.next(), b2.lowercased() == ASCII.Code.s,
            let b3 = iterator.next(), b3.lowercased() == ASCII.Code.i,
            let b4 = iterator.next(), b4.lowercased() == ASCII.Code.c,
            let b5 = iterator.next(), b5 == ASCII.Code.space
        else {
            throw Error.invalidFormat(
                String(ascii: asciiBytes),
                reason: "must start with 'Basic '"
            )
        }

        let base64Codes = Array(asciiBytes.dropFirst(6).drop { $0 == ASCII.Code.space })
        guard !base64Codes.isEmpty else {
            throw Error.invalidFormat(
                String(ascii: asciiBytes),
                reason: "missing credentials"
            )
        }

        guard let decoded = IETF.RFC.`4648`.Base64.decode(base64Codes) else {
            throw Error.invalidEncoding(
                String(ascii: asciiBytes),
                reason: "invalid Base64"
            )
        }

        guard let colonIndex = decoded.firstIndex(of: Byte(0x3A)) else {
            throw Error.invalidFormat(
                String(decoding: decoded, as: UTF8.self),
                reason: "credentials must contain colon separator"
            )
        }

        let userID = String(decoding: decoded[..<colonIndex], as: UTF8.self)
        let password = String(decoding: decoded[decoded.index(after: colonIndex)...], as: UTF8.self)

        try self.init(userID: userID, password: password)
    }
}

extension IETF.RFC.`7617`.Basic: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {

        buffer.append(contentsOf: [ASCII.Code].basic)
        buffer.append(ASCII.Code.space)

        let userPass = "\(value.userID):\(value.password)"
        let base64 = IETF.RFC.`4648`.Base64.encode([Byte](utf8: userPass))
        buffer.append(contentsOf: base64)
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        serializeBytes(value, into: &buffer)
    }

    private static func serializeBytes<Buffer: RangeReplaceableCollection>(
        _ credentials: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {

        buffer.append(contentsOf: [ASCII.Code].basic.map(\.byte))
        buffer.append(ASCII.Code.space.byte)

        let userPass = "\(credentials.userID):\(credentials.password)"
        let base64 = IETF.RFC.`4648`.Base64.encode([Byte](utf8: userPass))
        buffer.append(contentsOf: base64.map(\.byte))
    }
}

extension IETF.RFC.`7617`.Basic {

    public func authorizationHeaderValue() -> String {
        String(decoding: serialized, as: UTF8.self)
    }
}

extension IETF.RFC.`7617`.Basic: Swift::RawRepresentable {

    public var rawValue: String {
        String(decoding: serialized, as: UTF8.self)
    }

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`7617`.Basic: CustomStringConvertible {

    public var description: String {
        String(decoding: serialized, as: UTF8.self)
    }
}

extension IETF.RFC.`7617`.Basic: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(userID)
        hasher.combine(password)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.userID == rhs.userID && lhs.password == rhs.password
    }
}
