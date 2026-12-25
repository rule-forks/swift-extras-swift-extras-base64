import ExtrasBase64

struct Input {
    var base: Int
    var bytes: [UInt8]
    var encoded: [UInt8]

    static let base64 = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/-_".utf8)
    static let base32 = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567abcdefghijklmnopqrstuvwxyz".utf8)
    static let strays = Array("= +-_/!.01 8\t\n\r\u{0B}\u{0C}\u{00}".utf8) + [0x80, 0xC3, 0xFF]

    init(_ random: inout Random) {
        base = random.chance(50) ? 64 : 32
        let count = random.chance(10) ? random.number(40...700) : random.number(0...40)
        bytes = (0..<count).map { _ in UInt8(truncatingIfNeeded: random.next()) }
        let alphabet = base == 64 ? Input.base64 : Input.base32
        if random.chance(10) {
            encoded = (0..<random.number(0...24)).map { _ in
                random.chance(70) ? random.pick(alphabet) : random.pick(Input.strays)
            }
            return
        }
        if base == 64 {
            let url = random.chance(30)
            encoded = Base64.encodeToBytes(bytes: bytes, options: url ? .base64UrlAlphabet : [])
        } else {
            encoded = Base32.encodeToBytes(bytes: bytes)
            if random.chance(20) {
                encoded = encoded.map { (0x41...0x5A).contains($0) ? $0 + 32 : $0 }
            }
        }
        if random.chance(20) {
            while encoded.last == 0x3D { encoded.removeLast() }
        }
        guard random.chance(55) else { return }
        for _ in 0..<random.number(1...3) {
            let place = random.number(0...encoded.count)
            let near = random.chance(60) ? max(0, encoded.count - random.number(0...8)) : place
            switch random.number(0...7) {
            case 0: encoded.insert(random.pick(Input.strays), at: near)
            case 1: encoded.insert(random.pick(alphabet), at: near)
            case 2: if near < encoded.count { encoded.remove(at: near) }
            case 3: if near < encoded.count { encoded[near] = random.pick(Input.strays) }
            case 4: if near < encoded.count { encoded[near] = random.pick(alphabet) }
            case 5: encoded.append(0x3D)
            case 6: if encoded.last == 0x3D { encoded[encoded.count - 1] = random.pick(alphabet) }
            default: if !encoded.isEmpty { encoded.removeLast() }
            }
        }
    }

    var text: String {
        "Base\(base)\nbytes: \(bytes)\ntext: \(String(decoding: encoded, as: UTF8.self).debugDescription)\nas bytes: \(encoded)"
    }
}
