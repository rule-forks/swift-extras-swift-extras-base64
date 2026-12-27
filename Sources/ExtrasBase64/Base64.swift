//
//  Base64.swift
//  ExtrasBase64
//
//  From swift-extras/swift-extras-base64 1.2.0, under the Apache License 2.0 (LICENSE-APACHE, NOTICE).
//  Changed by rule.codes: the codec is that of ietf-rfc-4648.
//

public import ASCII
internal import Binary
public import Byte
public import Cardinal
public import IETF_RFC_4648

extension String {
    @inlinable
    public init(base64Encoding bytes: some Swift.Collection<UInt8>, options: Base64.EncodingOptions = []) {
        self = Base64.encodeToString(bytes: bytes, options: options)
    }

    @inlinable
    public func base64decoded(options: Base64.DecodingOptions = []) throws -> [UInt8] {
        try Base64.decode(string: self, options: options)
    }
}

public enum Base64 {}

extension Base64 {
    public struct EncodingOptions: OptionSet, Sendable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }

        public static let base64UrlAlphabet = EncodingOptions(rawValue: UInt(1 << 0))
        public static let omitPaddingCharacter = EncodingOptions(rawValue: UInt(1 << 1))
    }

    @inlinable
    public static func encodedLength(bytesCount count: Int, options: EncodingOptions = []) -> Int {
        let length = IETF.RFC.`4648`.Base64.length(
            encoding: Cardinal(UInt(count)),
            padding: options.contains(.omitPaddingCharacter) ? .omitted : .included
        )
        guard let length else {
            preconditionFailure("No number holds the encoded length")
        }
        return Int(bitPattern: length)
    }

    @inlinable
    public static func encodeToBytes(bytes: some Swift.Collection<UInt8>, options: EncodingOptions = []) -> [UInt8] {
        let capacity = encodedLength(bytesCount: bytes.count, options: options)

        let result = bytes.withContiguousStorageIfAvailable { input in
            unsafe [UInt8](unsafeUninitializedCapacity: capacity) { buffer, length in
                length = unsafe Self._encode(from: input, into: buffer, options: options)
            }
        }
        if let result {
            return result
        }

        return encodeToBytes(bytes: Array(bytes), options: options)
    }

    @inlinable
    public static func encodeToString(bytes: some Swift.Collection<UInt8>, options: EncodingOptions = []) -> String {
        let capacity = encodedLength(bytesCount: bytes.count, options: options)

        let result = bytes.withContiguousStorageIfAvailable { input in
            String(unsafeUninitializedCapacity: capacity) { buffer in
                unsafe Self._encode(from: input, into: buffer, options: options)
            }
        }
        if let result {
            return result
        }

        return encodeToString(bytes: Array(bytes), options: options)
    }

    @inlinable
    static func _encode(
        from input: UnsafeBufferPointer<UInt8>,
        into output: UnsafeMutableBufferPointer<UInt8>,
        options: EncodingOptions
    ) -> Int {
        precondition(
            output.count >= encodedLength(bytesCount: input.count, options: options),
            "Expected the output buffer to be at least as long as the encoded length"
        )
        let url = options.contains(.base64UrlAlphabet)
        let padding: IETF.RFC.`4648`.Padding = options.contains(.omitPaddingCharacter) ? .omitted : .included
        return unsafe input.withMemoryRebound(to: Byte.self) { bytes in
            unsafe output.withMemoryRebound(to: ASCII.Code.self) { codes in
                var written = unsafe OutputSpan(buffer: codes, initializedCount: 0)
                do {
                    if url {
                        try unsafe IETF.RFC.`4648`.Base64.URL.encode(bytes.span, into: &written, padding: padding)
                    } else {
                        try unsafe IETF.RFC.`4648`.Base64.encode(bytes.span, into: &written, padding: padding)
                    }
                } catch {
                    preconditionFailure("The output holds the encoded length, as checked above")
                }
                return unsafe written.finalize(for: codes)
            }
        }
    }
}

extension Base64 {
    public struct DecodingOptions: OptionSet, Sendable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }

        public static let base64UrlAlphabet = DecodingOptions(rawValue: UInt(1 << 0))
        public static let omitPaddingCharacter = DecodingOptions(rawValue: UInt(1 << 1))
    }

    public struct DecodingError: Swift.Error, Equatable, Sendable {
        @usableFromInline
        enum _Internal: Swift.Error, Equatable {
            case invalidLength
            case invalidCharacter(UInt8)
            case unexpectedPaddingCharacter
            case unexpectedEnd
        }

        @usableFromInline
        let value: _Internal

        @usableFromInline
        init(_ value: _Internal) {
            self.value = value
        }

        public static var invalidLength: Self { .init(.invalidLength) }
        public static func invalidCharacter(_ character: UInt8) -> Self { .init(.invalidCharacter(character)) }
        public static var unexpectedPaddingCharacter: Self { .init(.unexpectedPaddingCharacter) }
        public static var unexpectedEnd: Self { .init(.unexpectedEnd) }
    }

    @inlinable
    public static func decodedLength(bytesCount count: Int) -> Int {
        ((count + 3) / 4) * 3
    }

    @inlinable
    public static func decode(string encoded: String, options: DecodingOptions = []) throws -> [UInt8] {
        let decoded = try encoded.utf8.withContiguousStorageIfAvailable { input -> [UInt8] in
            try unsafe Self._bytes(from: input, options: options)
        }
        if let decoded {
            return decoded
        }

        var encoded = encoded
        encoded.makeContiguousUTF8()
        return try Self.decode(string: encoded, options: options)
    }

    @inlinable
    public static func decode(bytes: some Swift.Collection<UInt8>, options: DecodingOptions = []) throws -> [UInt8] {
        let decoded = try bytes.withContiguousStorageIfAvailable { input -> [UInt8] in
            try unsafe Self._bytes(from: input, options: options)
        }
        if let decoded {
            return decoded
        }

        return try Self.decode(bytes: Array(bytes), options: options)
    }

    @inlinable
    static func _bytes(from input: UnsafeBufferPointer<UInt8>, options: DecodingOptions) throws -> [UInt8] {
        guard input.count > 0 else {
            return []
        }
        return try unsafe [UInt8](unsafeUninitializedCapacity: decodedLength(bytesCount: input.count)) { output, length in
            length = try unsafe Self._decode(from: input, into: output, options: options)
        }
    }

    @inlinable
    static func _decode(
        from input: UnsafeBufferPointer<UInt8>,
        into output: UnsafeMutableBufferPointer<UInt8>,
        options: DecodingOptions
    ) throws -> Int {
        let omitted = options.contains(.omitPaddingCharacter)
        let remaining = input.count % 4
        if remaining == 1 || (!omitted && remaining != 0) {
            throw DecodingError.invalidLength
        }
        precondition(
            output.count >= decodedLength(bytesCount: input.count),
            "Expected the out buffer to be at least as long as outputLength"
        )
        let url = options.contains(.base64UrlAlphabet)
        let padding: IETF.RFC.`4648`.Padding.Requirement = omitted ? .optional : .included
        let strictness = IETF.RFC.`4648`.Strictness(rejectWhitespace: true, rejectNonzeroTrailingBits: false)
        do throws(IETF.RFC.`4648`.Error) {
            return try unsafe input.withMemoryRebound(to: ASCII.Code.self) { codes throws(IETF.RFC.`4648`.Error) in
                try unsafe output.withMemoryRebound(to: Byte.self) { bytes throws(IETF.RFC.`4648`.Error) in
                    var written = unsafe OutputSpan(buffer: bytes, initializedCount: 0)
                    if url {
                        try unsafe IETF.RFC.`4648`.Base64.URL.decode(
                            codes.span,
                            into: &written,
                            strictness: strictness,
                            padding: padding
                        )
                    } else {
                        try unsafe IETF.RFC.`4648`.Base64.decode(
                            codes.span,
                            into: &written,
                            strictness: strictness,
                            padding: padding
                        )
                    }
                    return unsafe written.finalize(for: bytes)
                }
            }
        } catch {
            switch error {
            case .character(let byte, at: _): throw DecodingError.invalidCharacter(byte.bitPattern)
            case .length: throw DecodingError.invalidLength
            case .full: preconditionFailure("The output holds the decoded length, as checked above")
            }
        }
    }
}
