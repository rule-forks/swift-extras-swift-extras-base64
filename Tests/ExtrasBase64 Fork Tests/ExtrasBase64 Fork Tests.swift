import ExtrasBase64
import Testing

@Suite
struct `ExtrasBase64 Fork Tests` {
    @Test(arguments: ["AA=A", "AB=", "AAAA="])
    func `Base64 refuses padding that completes no group`(text: String) {
        #expect(throws: Base64.DecodingError.self) {
            try Base64.decode(string: text, options: .omitPaddingCharacter)
        }
    }

    @Test
    func `a refused Base64 text names the byte that is not allowed`() {
        #expect(throws: Base64.DecodingError.invalidCharacter(UInt8(ascii: "!"))) {
            try Base64.decode(string: "AB!DAAAA")
        }
    }

    @Test
    func `Base64 does not look at the bits after the last byte`() throws {
        #expect(try Base64.decode(string: "AB==") == [0])
    }

    @Test(arguments: ["MZXW6+==", "MY ====", "MY=", "MY=======", "M", "="])
    func `Base32 refuses what no encoder writes`(text: String) {
        #expect(throws: Base32.DecodingError.invalidCharacter) {
            try Base32.decode(string: text)
        }
    }

    @Test(arguments: ["MZ XW6===", "MZXW+6===", "\r\nMZXW6"])
    func `Base32 passes over white space and plus before the padding when asked`(text: String) throws {
        #expect(try Base32.decode(string: text, options: .allowNullCharacters) == Array("foo".utf8))
    }

    @Test(arguments: ["MZXW6=== ", "MZXW6= ==", "MZXW6\u{0B}"])
    func `Base32 refuses white space after the padding also when asked`(text: String) {
        #expect(throws: Base32.DecodingError.invalidCharacter) {
            try Base32.decode(string: text, options: .allowNullCharacters)
        }
    }
}
