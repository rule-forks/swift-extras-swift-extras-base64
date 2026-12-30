#if (os(macOS) || os(Linux)) && !DEBUG
import Benchmark
import ExtrasBase64
import Testing

private let bytes: [UInt8] = Array("foobar".utf8)
private let base32: [UInt8] = Array("MZXW6YTB".utf8)
private let base64: [UInt8] = Array("Zm9vYmFy".utf8)

/// Runs `body` with 64 writable bytes that are not part of the count.
private func withRoom(_ body: (UnsafeMutableBufferPointer<UInt8>) -> Void) {
    let room = UnsafeMutableBufferPointer<UInt8>.allocate(capacity: 64)
    unsafe room.initialize(repeating: 0)
    defer { unsafe room.deallocate() }
    unsafe body(room)
}

extension Allocations {
    @Test
    func `the calls of Base32 that take a span`() {
        Self.record("String.init(base32Encoding: Swift.Span<UInt8>, options: Base32.EncodingOptions)", expected: 1) {
            Benchmark.consume(String(base32Encoding: bytes.span))
        }
        Self.record("Base32.encodeToBytes(bytes: Swift.Span<UInt8>, options: EncodingOptions)", expected: 1) {
            Benchmark.consume(Base32.encodeToBytes(bytes: bytes.span))
        }
        Self.record("Base32.encodeToString(bytes: Swift.Span<UInt8>, options: EncodingOptions)", expected: 1) {
            Benchmark.consume(Base32.encodeToString(bytes: bytes.span))
        }
        Self.record("Base32.decode(bytes: Swift.Span<UInt8>, options: DecodingOptions)", expected: 1) {
            Benchmark.consume(try? Base32.decode(bytes: base32.span))
        }
        unsafe withRoom { room in
            Self.record(
                "Base32.encode(bytes: Swift.Span<UInt8>, into: inout Swift.MutableSpan<UInt8>, options: EncodingOptions)",
                expected: 0
            ) {
                var output = unsafe MutableSpan(_unsafeElements: room)
                Benchmark.consume(Base32.encode(bytes: bytes.span, into: &output))
            }
            Self.record(
                "Base32.encode(bytes: Swift.Span<UInt8>, into: inout Swift.OutputSpan<UInt8>, options: EncodingOptions)",
                expected: 0
            ) {
                var output = unsafe OutputSpan(buffer: room, initializedCount: 0)
                Base32.encode(bytes: bytes.span, into: &output)
                Benchmark.consume(unsafe output.finalize(for: room))
            }
            Self.record(
                "Base32.decode(bytes: Swift.Span<UInt8>, into: inout Swift.MutableSpan<UInt8>, options: DecodingOptions)",
                expected: 0
            ) {
                var output = unsafe MutableSpan(_unsafeElements: room)
                Benchmark.consume(try? Base32.decode(bytes: base32.span, into: &output))
            }
            Self.record(
                "Base32.decode(bytes: Swift.Span<UInt8>, into: inout Swift.OutputSpan<UInt8>, options: DecodingOptions)",
                expected: 0
            ) {
                var output = unsafe OutputSpan(buffer: room, initializedCount: 0)
                do { try Base32.decode(bytes: base32.span, into: &output) } catch {}
                Benchmark.consume(unsafe output.finalize(for: room))
            }
        }
    }

    @Test
    func `the calls of Base64 that take a span`() {
        Self.record("String.init(base64Encoding: Swift.Span<UInt8>, options: Base64.EncodingOptions)", expected: 1) {
            Benchmark.consume(String(base64Encoding: bytes.span))
        }
        Self.record("Base64.encodeToBytes(bytes: Swift.Span<UInt8>, options: EncodingOptions)", expected: 1) {
            Benchmark.consume(Base64.encodeToBytes(bytes: bytes.span))
        }
        Self.record("Base64.encodeToString(bytes: Swift.Span<UInt8>, options: EncodingOptions)", expected: 1) {
            Benchmark.consume(Base64.encodeToString(bytes: bytes.span))
        }
        Self.record("Base64.decode(bytes: Swift.Span<UInt8>, options: DecodingOptions)", expected: 1) {
            Benchmark.consume(try? Base64.decode(bytes: base64.span))
        }
        unsafe withRoom { room in
            Self.record(
                "Base64.encode(bytes: Swift.Span<UInt8>, into: inout Swift.MutableSpan<UInt8>, options: EncodingOptions)",
                expected: 0
            ) {
                var output = unsafe MutableSpan(_unsafeElements: room)
                Benchmark.consume(Base64.encode(bytes: bytes.span, into: &output))
            }
            Self.record(
                "Base64.encode(bytes: Swift.Span<UInt8>, into: inout Swift.OutputSpan<UInt8>, options: EncodingOptions)",
                expected: 0
            ) {
                var output = unsafe OutputSpan(buffer: room, initializedCount: 0)
                Base64.encode(bytes: bytes.span, into: &output)
                Benchmark.consume(unsafe output.finalize(for: room))
            }
            Self.record(
                "Base64.decode(bytes: Swift.Span<UInt8>, into: inout Swift.MutableSpan<UInt8>, options: DecodingOptions)",
                expected: 0
            ) {
                var output = unsafe MutableSpan(_unsafeElements: room)
                Benchmark.consume(try? Base64.decode(bytes: base64.span, into: &output))
            }
            Self.record(
                "Base64.decode(bytes: Swift.Span<UInt8>, into: inout Swift.OutputSpan<UInt8>, options: DecodingOptions)",
                expected: 0
            ) {
                var output = unsafe OutputSpan(buffer: room, initializedCount: 0)
                do { try Base64.decode(bytes: base64.span, into: &output) } catch {}
                Benchmark.consume(unsafe output.finalize(for: room))
            }
        }
    }
}
#endif
