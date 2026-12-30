//
//  Base32.swift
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
    public init(base32Encoding bytes: some Swift.Collection<UInt8>, options: Base32.EncodingOptions = []) {
        self = Base32.encodeToString(bytes: bytes, options: options)
    }

    @inlinable
    public func base32decoded(options: Base32.DecodingOptions = []) throws -> [UInt8] {
        try Base32.decode(string: self, options: options)
    }
}

public enum Base32 {
    public struct EncodingOptions: OptionSet, Sendable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }

        public static let omitPaddingCharacter = EncodingOptions(rawValue: UInt(1 << 0))
    }

    public struct DecodingOptions: OptionSet, Sendable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }

        public static let allowNullCharacters = DecodingOptions(rawValue: UInt(1 << 0))
    }

    public struct DecodingError: Swift.Error, Equatable, Sendable {
        @usableFromInline
        enum _Internal: Equatable, Sendable {
            case invalidCharacter
        }

        @usableFromInline
        let value: _Internal

        @usableFromInline
        init(_ value: _Internal) {
            self.value = value
        }

        public static var invalidCharacter: Self { .init(.invalidCharacter) }
    }

    @inlinable
    public static func encodedLength(bytesCount count: Int, options: EncodingOptions = []) -> Int {
        let length = IETF.RFC.`4648`.Base32.length(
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
    public static func decodedLength(bytesCount count: Int) -> Int {
        ((count + 7) / 8) * 5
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
        let capacity = Int(bitPattern: IETF.RFC.`4648`.Base32.capacity(decoding: Cardinal(UInt(input.count))))
        return try unsafe [UInt8](unsafeUninitializedCapacity: capacity) { output, length in
            length = try unsafe Self._decode(from: input, into: output, options: options)
        }
    }
}

extension Base32 {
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
        let padding: IETF.RFC.`4648`.Padding = options.contains(.omitPaddingCharacter) ? .omitted : .included
        return unsafe input.withMemoryRebound(to: Byte.self) { bytes in
            unsafe output.withMemoryRebound(to: ASCII.Code.self) { codes in
                var written = unsafe OutputSpan(buffer: codes, initializedCount: 0)
                do {
                    try unsafe IETF.RFC.`4648`.Base32.encode(bytes.span, into: &written, padding: padding)
                } catch {
                    preconditionFailure("The output holds the encoded length, as checked above")
                }
                return unsafe written.finalize(for: codes)
            }
        }
    }

    @inlinable
    static func _decode(
        from input: UnsafeBufferPointer<UInt8>,
        into output: UnsafeMutableBufferPointer<UInt8>,
        options: DecodingOptions
    ) throws -> Int {
        if options.contains(.allowNullCharacters) {
            let end = unsafe input.firstIndex(of: 0x3D) ?? input.endIndex
            if unsafe input[..<end].contains(where: Self._isPassedOver) {
                var kept = unsafe input[..<end].filter { !Self._isPassedOver($0) }
                unsafe kept.append(contentsOf: input[end...])
                return try kept.withUnsafeBufferPointer { kept in
                    try unsafe Self._read(from: kept, into: output)
                }
            }
        }
        return try unsafe Self._read(from: input, into: output)
    }

    @inlinable
    static func _isPassedOver(_ byte: UInt8) -> Bool {
        switch byte {
        case 0x09, 0x0A, 0x0D, 0x20, 0x2B: true
        default: false
        }
    }

    @inlinable
    static func _read(
        from input: UnsafeBufferPointer<UInt8>,
        into output: UnsafeMutableBufferPointer<UInt8>
    ) throws -> Int {
        let strictness = IETF.RFC.`4648`.Strictness(rejectWhitespace: true, rejectNonzeroTrailingBits: false)
        do throws(IETF.RFC.`4648`.Error) {
            return try unsafe input.withMemoryRebound(to: ASCII.Code.self) { codes throws(IETF.RFC.`4648`.Error) in
                try unsafe output.withMemoryRebound(to: Byte.self) { bytes throws(IETF.RFC.`4648`.Error) in
                    var written = unsafe OutputSpan(buffer: bytes, initializedCount: 0)
                    try unsafe IETF.RFC.`4648`.Base32.decode(
                        codes.span,
                        into: &written,
                        strictness: strictness,
                        padding: .optional
                    )
                    return unsafe written.finalize(for: bytes)
                }
            }
        } catch {
            if case .full = error {
                preconditionFailure("The output must hold the decoded bytes")
            }
            throw DecodingError.invalidCharacter
        }
    }
}
