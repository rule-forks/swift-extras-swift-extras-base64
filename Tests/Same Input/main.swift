import ExtrasBase64

Same(
    make: Input.init,
    show: \.text,
    causes: Input.causes,
    operations: [
        ("write Base64", { Input.encode64($0) }),
        ("write Base32", { Input.encode32($0) }),
        ("read Base64", { try Input.decode64($0, options: 0) }),
        ("read Base64URL", { try Input.decode64($0, options: 1) }),
        ("read Base64 without padding", { try Input.decode64($0, options: 2) }),
        ("read Base64URL without padding", { try Input.decode64($0, options: 3) }),
        ("read Base32", { try Input.decode32($0, options: 0) }),
        ("read Base32 with white space", { try Input.decode32($0, options: 1) }),
    ]
).run()
