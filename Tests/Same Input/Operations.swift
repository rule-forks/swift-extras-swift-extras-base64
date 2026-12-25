import ExtrasBase64

extension Input {
    static func encode64(_ input: Input) -> String {
        guard input.base == 64 else { return "" }
        var all = ""
        for raw in 0..<4 {
            let options = Base64.EncodingOptions(rawValue: UInt(raw))
            let length = Base64.encodedLength(bytesCount: input.bytes.count, options: options)
            all += "\(length) \(Base64.encodeToString(bytes: input.bytes, options: options))"
            all += " \(Base64.encodeToBytes(bytes: input.bytes.reversed().reversed(), options: options))"
            all += " \(String(base64Encoding: input.bytes.span, options: options))"
            all += " \(Base64.encodeToBytes(bytes: input.bytes.span, options: options))"
            all += " \([UInt8](capacity: length) { span in _ = Base64.encode(bytes: input.bytes.span, into: &span, options: options) })\n"
        }
        return all
    }

    static func encode32(_ input: Input) -> String {
        guard input.base == 32 else { return "" }
        var all = ""
        for raw in 0..<2 {
            let options = Base32.EncodingOptions(rawValue: UInt(raw))
            let length = Base32.encodedLength(bytesCount: input.bytes.count, options: options)
            all += "\(length) \(Base32.encodeToString(bytes: input.bytes, options: options))"
            all += " \(Base32.encodeToBytes(bytes: input.bytes.reversed().reversed(), options: options))"
            all += " \(String(base32Encoding: input.bytes.span, options: options))"
            all += " \(Base32.encodeToBytes(bytes: input.bytes.span, options: options))"
            all += " \([UInt8](capacity: length) { span in _ = Base32.encode(bytes: input.bytes.span, into: &span, options: options) })\n"
        }
        return all
    }

    static func decode64(_ input: Input, options raw: UInt) throws -> String {
        guard input.base == 64 else { return "" }
        let options = Base64.DecodingOptions(rawValue: raw)
        let length = Base64.decodedLength(bytesCount: input.encoded.count)
        let bytes = try Base64.decode(bytes: input.encoded, options: options)
        let apart = try Base64.decode(bytes: input.encoded.reversed().reversed(), options: options)
        let spanned = try Base64.decode(bytes: input.encoded.span, options: options)
        let written = try [UInt8](capacity: length) { span in
            _ = try Base64.decode(bytes: input.encoded.span, into: &span, options: options)
        }
        var all = "\(length) \(bytes) \(apart) \(spanned) \(written)"
        if String(validating: input.encoded, as: UTF8.self) != nil {
            let text = String(decoding: input.encoded, as: UTF8.self)
            all += " \(try Base64.decode(string: text, options: options))"
            all += " \(try text.base64decoded(options: options))"
        }
        return all
    }

    static func decode32(_ input: Input, options raw: UInt) throws -> String {
        guard input.base == 32 else { return "" }
        let options = Base32.DecodingOptions(rawValue: raw)
        let length = Base32.decodedLength(bytesCount: input.encoded.count)
        let bytes = try Base32.decode(bytes: input.encoded, options: options)
        let apart = try Base32.decode(bytes: input.encoded.reversed().reversed(), options: options)
        let spanned = try Base32.decode(bytes: input.encoded.span, options: options)
        let written = try [UInt8](capacity: length) { span in
            _ = try Base32.decode(bytes: input.encoded.span, into: &span, options: options)
        }
        var all = "\(length) \(bytes) \(apart) \(spanned) \(written)"
        if String(validating: input.encoded, as: UTF8.self) != nil {
            let text = String(decoding: input.encoded, as: UTF8.self)
            all += " \(try Base32.decode(string: text, options: options))"
            all += " \(try text.base32decoded(options: options))"
        }
        return all
    }
}
