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
        try self.init(text.utf8.lazy.map(Byte.init(bitPattern:)), text: text)
    }

    @inlinable
    public init<Bytes: Swift::Collection>(
        ascii bytes: Bytes
    ) throws(IETF.RFC.`7617`.Basic.Error)
    where Bytes.Element == Byte {

        try self.init(bytes, text: String(decoding: bytes, as: UTF8.self))
    }

    @inlinable
    init<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        text: @autoclosure () -> String
    ) throws(IETF.RFC.`7617`.Basic.Error)
    where Bytes.Element == Byte {

        guard bytes.count > 6 else {
            if bytes.isEmpty { throw IETF.RFC.`7617`.Basic.Error.empty }
            let isASCII = bytes.allSatisfy { byte in byte.underlying < 0x80 }
            throw IETF.RFC.`7617`.Basic.Error.invalidFormat(
                text(),
                reason: isASCII ? "too short" : "non-ASCII byte"
            )
        }

        let codes: [ASCII.Code]
        do throws(ASCII.Code.Error) {
            codes = try bytes.map { byte throws(ASCII.Code.Error) in try ASCII.Code(byte) }
        } catch {
            throw IETF.RFC.`7617`.Basic.Error.invalidFormat(text(), reason: "non-ASCII byte")
        }
        try self.init(codes: codes)
    }

    @usableFromInline
    init(codes byteArray: [ASCII.Code]) throws(IETF.RFC.`7617`.Basic.Error) {
        let isBasic = zip(byteArray.prefix(5), [ASCII.Code].basicLower).allSatisfy { code, lower in
            code.lowercased() == lower
        }
        guard isBasic && byteArray.dropFirst(5).first == ASCII.Code.space else {
            throw IETF.RFC.`7617`.Basic.Error.invalidFormat(
                String(ascii: byteArray),
                reason: "must start with 'Basic '"
            )
        }

        var realm: String?
        var charset: String?

        func parse(_ parameter: ArraySlice<ASCII.Code>) {
            let key = parameter.prefix { $0 != ASCII.Code.equalsSign }
            guard key.count < parameter.count else { return }

            var value = parameter.dropFirst(key.count).dropFirst()
            let isQuoted =
                value.count >= 2 && value.first == ASCII.Code.quotationMark
                && value.last == ASCII.Code.quotationMark
            if isQuoted {
                value = value.dropFirst().dropLast()
            }

            var escaped = false
            let codes = value.filter { code in
                escaped = isQuoted && !escaped && code == ASCII.Code.reverseSolidus
                return !escaped
            }

            switch String(ascii: key).lowercased() {
            case "realm": realm = String(ascii: codes)
            case "charset": charset = String(ascii: codes)
            default: break
            }
        }

        var rest = byteArray.dropFirst(6)
        while !rest.isEmpty {
            var inQuotes = false
            var escaped = false
            let parameter = rest.prefix { code in
                if code == ASCII.Code.comma && !inQuotes { return false }
                if escaped {
                    escaped = false
                } else if inQuotes && code == ASCII.Code.reverseSolidus {
                    escaped = true
                } else if code == ASCII.Code.quotationMark {
                    inQuotes = !inQuotes
                }
                return true
            }
            parse(Self.trimmed(parameter))
            rest = rest.dropFirst(parameter.count).dropFirst()
        }

        guard let realmValue = realm else {
            throw IETF.RFC.`7617`.Basic.Error.invalidFormat(
                String(ascii: byteArray),
                reason: "realm parameter is required"
            )
        }

        try self.init(realm: realmValue, charset: charset)
    }

    private static func trimmed(_ codes: ArraySlice<ASCII.Code>) -> ArraySlice<ASCII.Code> {
        var codes = codes.drop(while: isBlank)
        while let last = codes.last, isBlank(last) {
            codes = codes.dropLast()
        }
        return codes
    }

    private static func isBlank(_ code: ASCII.Code) -> Bool {
        code == ASCII.Code.space || code == ASCII.Code.htab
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
