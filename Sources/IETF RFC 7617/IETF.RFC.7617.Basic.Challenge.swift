public import ASCII
public import ASCII_Grammar
public import Binary
internal import INCITS_4

extension IETF.RFC.`7617`.Basic {

    @frozen public struct Challenge {

        public let realm: String

        public let charset: String?

        private init(__unchecked: Void, realm: String, charset: String?) {
            self.realm = realm
            self.charset = charset
        }

        public init(realm: String, charset: String? = nil) throws(IETF.RFC.`7617`.Basic.Error) {

            guard realm.utf8.allSatisfy({ $0 < 0x80 }) else {
                throw IETF.RFC.`7617`.Basic.Error.invalidFormat(
                    realm,
                    reason: "realm must be ASCII"
                )
            }

            if let charset {
                guard charset.lowercased() == "utf-8" else {
                    throw IETF.RFC.`7617`.Basic.Error.invalidCharset(charset)
                }
            }

            self.init(__unchecked: (), realm: realm, charset: charset)
        }
    }
}

extension IETF.RFC.`7617`.Basic.Challenge: ASCII.Parseable {

    public init(_ string: some StringProtocol) throws(IETF.RFC.`7617`.Basic.Error) {
        let text = String(string)
        guard text.utf8.count > 6 || !text.utf8.allSatisfy({ $0 < 0x80 }) else {
            if text.isEmpty { throw IETF.RFC.`7617`.Basic.Error.empty }
            throw IETF.RFC.`7617`.Basic.Error.invalidFormat(text, reason: "too short")
        }
        try self.init(ascii: text.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    @inlinable
    public init<Bytes: Swift::Collection>(
        ascii bytes: Bytes
    ) throws(IETF.RFC.`7617`.Basic.Error)
    where Bytes.Element == Byte {

        guard bytes.allSatisfy({ byte in byte.underlying < 0x80 }) else {
            throw IETF.RFC.`7617`.Basic.Error.invalidFormat(
                String(decoding: bytes, as: UTF8.self),
                reason: "non-ASCII byte"
            )
        }
        guard !bytes.isEmpty else { throw IETF.RFC.`7617`.Basic.Error.empty }

        guard bytes.count > 6 else {
            throw IETF.RFC.`7617`.Basic.Error.invalidFormat(
                String(decoding: bytes, as: UTF8.self),
                reason: "too short"
            )
        }

        let byteArray: [ASCII.Code]
        do throws(ASCII.Code.Error) {
            byteArray = try bytes.map { byte throws(ASCII.Code.Error) in try ASCII.Code(byte) }
        } catch {
            throw IETF.RFC.`7617`.Basic.Error.invalidFormat(
                String(decoding: bytes, as: UTF8.self),
                reason: "non-ASCII byte"
            )
        }
        try self.init(codes: byteArray)
    }

    @usableFromInline
    init(codes byteArray: [ASCII.Code]) throws(IETF.RFC.`7617`.Basic.Error) {
        let isBasic = zip(byteArray.prefix(5), [ASCII.Code].basicLower).allSatisfy { code, lower in
            code.lowercased() == lower
        }
        guard isBasic && byteArray[5] == ASCII.Code.space else {
            throw IETF.RFC.`7617`.Basic.Error.invalidFormat(
                String(ascii: byteArray),
                reason: "must start with 'Basic '"
            )
        }

        let paramBytes = Array(byteArray.dropFirst(6))

        var realm: String?
        var charset: String?

        var start = 0
        func parseParam(_ lo: Int, _ hi: Int) {

            var a = lo
            var b = hi
            while a < b && (paramBytes[a] == ASCII.Code.space || paramBytes[a] == ASCII.Code.htab) {
                a &+= 1
            }
            while b > a
                && (paramBytes[b &- 1] == ASCII.Code.space || paramBytes[b &- 1] == ASCII.Code.htab)
            { b &-= 1 }
            guard a < b else { return }

            guard let eq = (a..<b).first(where: { paramBytes[$0] == ASCII.Code.equalsSign })
            else { return }

            let key = String(ascii: paramBytes[a..<eq]).lowercased()

            var vlo = eq &+ 1
            var vhi = b
            var isQuoted = false
            if vhi &- vlo >= 2 && paramBytes[vlo] == ASCII.Code.quotationMark
                && paramBytes[vhi &- 1] == ASCII.Code.quotationMark
            {
                vlo &+= 1
                vhi &-= 1
                isQuoted = true
            }
            var codes: [ASCII.Code] = []
            var escaped = false
            for code in paramBytes[vlo..<vhi] {
                if isQuoted && !escaped && code == ASCII.Code.reverseSolidus {
                    escaped = true
                } else {
                    codes.append(code)
                    escaped = false
                }
            }
            let value = String(ascii: codes)

            switch key {
            case "realm": realm = value
            case "charset": charset = value
            default: break
            }
        }

        var inQuotes = false
        var escaped = false
        for idx in paramBytes.indices {
            let code = paramBytes[idx]
            if escaped {
                escaped = false
            } else if inQuotes && code == ASCII.Code.reverseSolidus {
                escaped = true
            } else if code == ASCII.Code.quotationMark {
                inQuotes.toggle()
            } else if code == ASCII.Code.comma && !inQuotes {
                parseParam(start, idx)
                start = idx &+ 1
            }
        }
        parseParam(start, paramBytes.count)

        guard let realmValue = realm else {
            throw IETF.RFC.`7617`.Basic.Error.invalidFormat(
                String(ascii: byteArray),
                reason: "realm parameter is required"
            )
        }

        try self.init(realm: realmValue, charset: charset)
    }
}

extension IETF.RFC.`7617`.Basic.Challenge: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        value.write { buffer.append(ASCII.Code(unchecked: Byte(bitPattern: $0))) }
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        value.write { buffer.append(Byte(bitPattern: $0)) }
    }

    private func write(_ emit: (UInt8) -> Void) {
        let quote = ASCII.Code.quotationMark.underlying
        let backslash = ASCII.Code.reverseSolidus.underlying

        "Basic realm=".utf8.forEach(emit)
        emit(quote)
        for code in realm.utf8 {
            if code == quote || code == backslash {
                emit(backslash)
            }
            emit(code)
        }
        emit(quote)

        if let charset {
            ", charset=".utf8.forEach(emit)
            emit(quote)
            charset.utf8.forEach(emit)
            emit(quote)
        }
    }
}

extension IETF.RFC.`7617`.Basic.Challenge: Swift::RawRepresentable {

    public var rawValue: String {
        var text = ""
        write { text.unicodeScalars.append(Unicode.Scalar($0)) }
        return text
    }

    public init?(rawValue: String) {
        do throws(IETF.RFC.`7617`.Basic.Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`7617`.Basic.Challenge: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`7617`.Basic.Challenge: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(realm)
        hasher.combine(charset?.lowercased())
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.realm == rhs.realm && lhs.charset?.lowercased() == rhs.charset?.lowercased()
    }
}
