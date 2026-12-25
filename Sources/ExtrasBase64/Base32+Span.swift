//
//  Base32+Span.swift
//  ExtrasBase64
//
//  From swift-extras/swift-extras-base64 1.2.0, under the Apache License 2.0 (LICENSE-APACHE, NOTICE).
//  Changed by rule.codes: the codec is that of ietf-rfc-4648.
//

extension String {
    @inlinable
    public init(base32Encoding bytes: Swift.Span<UInt8>, options: Base32.EncodingOptions = []) {
        self = Base32.encodeToString(bytes: bytes, options: options)
    }
}

extension Base32 {
    @inlinable
    @_lifetime(output: copy output)
    public static func encode(
        bytes: Swift.Span<UInt8>,
        into output: inout Swift.MutableSpan<UInt8>,
        options: EncodingOptions = []
    ) -> Int {
        bytes.withUnsafeBufferPointer { input in
            output.withUnsafeMutableBufferPointer { output in
                unsafe Self._encode(from: input, into: output, options: options)
            }
        }
    }

    @inlinable
    @discardableResult
    @_lifetime(output: copy output)
    public static func encode(
        bytes: Swift.Span<UInt8>,
        into output: inout Swift.OutputSpan<UInt8>,
        options: EncodingOptions = []
    ) -> Int {
        bytes.withUnsafeBufferPointer { input in
            unsafe output.withUnsafeMutableBufferPointer { buffer, initializedCount in
                let free = unsafe UnsafeMutableBufferPointer(rebasing: buffer[initializedCount...])
                let written = unsafe Self._encode(from: input, into: free, options: options)
                initializedCount += written
                return written
            }
        }
    }

    @inlinable
    public static func encodeToBytes(bytes: Swift.Span<UInt8>, options: EncodingOptions = []) -> [UInt8] {
        let capacity = encodedLength(bytesCount: bytes.count, options: options)

        return bytes.withUnsafeBufferPointer { input in
            unsafe [UInt8](unsafeUninitializedCapacity: capacity) { buffer, length in
                length = unsafe Self._encode(from: input, into: buffer, options: options)
            }
        }
    }

    @inlinable
    public static func encodeToString(bytes: Swift.Span<UInt8>, options: EncodingOptions = []) -> String {
        let capacity = encodedLength(bytesCount: bytes.count, options: options)

        return bytes.withUnsafeBufferPointer { input in
            String(unsafeUninitializedCapacity: capacity) { buffer in
                unsafe Self._encode(from: input, into: buffer, options: options)
            }
        }
    }
}

extension Base32 {
    @inlinable
    @_lifetime(output: copy output)
    public static func decode(
        bytes: Swift.Span<UInt8>,
        into output: inout Swift.MutableSpan<UInt8>,
        options: DecodingOptions = []
    ) throws -> Int {
        guard bytes.count > 0 else {
            return 0
        }
        return try bytes.withUnsafeBufferPointer { input in
            try output.withUnsafeMutableBufferPointer { output in
                try unsafe Self._decode(from: input, into: output, options: options)
            }
        }
    }

    @inlinable
    @discardableResult
    @_lifetime(output: copy output)
    public static func decode(
        bytes: Swift.Span<UInt8>,
        into output: inout Swift.OutputSpan<UInt8>,
        options: DecodingOptions = []
    ) throws -> Int {
        guard bytes.count > 0 else {
            return 0
        }
        return try bytes.withUnsafeBufferPointer { input in
            try unsafe output.withUnsafeMutableBufferPointer { buffer, initializedCount in
                let free = unsafe UnsafeMutableBufferPointer(rebasing: buffer[initializedCount...])
                let written = try unsafe Self._decode(from: input, into: free, options: options)
                initializedCount += written
                return written
            }
        }
    }

    @inlinable
    public static func decode(bytes: Swift.Span<UInt8>, options: DecodingOptions = []) throws -> [UInt8] {
        try bytes.withUnsafeBufferPointer { input in
            try unsafe Self._bytes(from: input, options: options)
        }
    }
}
