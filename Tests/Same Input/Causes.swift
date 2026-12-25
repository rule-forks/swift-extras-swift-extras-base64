extension Input {
    static let causes: [(name: String, without: (Input) -> Input)] = [
        ("a character after padding", { $0.changed(base: 64, closingPadding) }),
        ("padding cut short", { $0.changed(base: 64, fillingPadding) }),
        ("white space or a plus sign in Base32", { $0.changed(base: 32, withoutPassedOver) }),
        ("padding that completes no group", { $0.changed(base: 32, withoutPadding) }),
        ("a length no encoder writes", { $0.changed(base: 32, withoutRest) }),
    ]

    private func changed(base: Int, _ change: ([UInt8]) -> [UInt8]) -> Input {
        guard self.base == base else { return self }
        var input = self
        input.encoded = change(encoded)
        return input
    }

    private static func closingPadding(_ text: [UInt8]) -> [UInt8] {
        var text = text
        if text.count >= 2, text.count % 4 == 0, text[text.count - 2] == 0x3D, text[text.count - 1] != 0x3D {
            text[text.count - 1] = 0x3D
        }
        return text
    }

    private static func fillingPadding(_ text: [UInt8]) -> [UInt8] {
        var text = text
        if text.count % 4 == 3, text.last == 0x3D, text[text.count - 2] != 0x3D {
            text.append(0x3D)
        }
        return text
    }

    private static func withoutPassedOver(_ text: [UInt8]) -> [UInt8] {
        text.filter { ![0x09, 0x0A, 0x0D, 0x20, 0x2B].contains($0) }
    }

    private static func withoutPadding(_ text: [UInt8]) -> [UInt8] {
        var text = text
        while text.last == 0x3D { text.removeLast() }
        return text
    }

    private static func withoutRest(_ text: [UInt8]) -> [UInt8] {
        var data = withoutPadding(text)
        let padding = text.count - data.count
        guard [1, 3, 6].contains(data.count % 8) else { return text }
        data.removeLast()
        return data + Array(repeating: 0x3D, count: padding)
    }
}
