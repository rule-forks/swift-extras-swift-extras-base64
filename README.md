# swift-extras-swift-extras-base64

A fork of [swift-extras/swift-extras-base64](https://github.com/swift-extras/swift-extras-base64) 1.2.0: its API over rule.codes' packages. Not affiliated with swift-extras.

The original is the work of swift-extras, under the Apache 2.0 licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-APACHE` and `NOTICE`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of [swift-extras-base64](https://github.com/swift-extras/swift-extras-base64) 1.2.0, over rule.codes.

Code that is written against swift-extras-base64 builds against this package when its manifest changes the lines below. The module is still `ExtrasBase64`.

Base64, Base64 URL and Base32 are read and written by [ietf-rfc-4648](https://github.com/rule-codes/ietf-rfc-4648), rule.codes' codec for RFC 4648. This package gives it the original's names, options and errors.

```swift
// swift-extras-base64's package
.package(url: "https://github.com/swift-extras/swift-extras-base64.git", from: "1.2.0")
.product(name: "ExtrasBase64", package: "swift-extras-base64")

// This fork
.package(url: "https://github.com/rule-forks/swift-extras-swift-extras-base64", branch: "main")
.product(name: "ExtrasBase64", package: "swift-extras-swift-extras-base64")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it.

Where another dependency still takes the original, the root package also sets a mirror, with the original's URL exactly as that dependency writes it, `.git` included:

```sh
swift package config set-mirror --original https://github.com/swift-extras/swift-extras-base64.git --mirror https://github.com/rule-forks/swift-extras-swift-extras-base64
```

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27. No rule.codes package depends on this one.

The original reads some texts that RFC 4648 does not allow. This fork refuses them. `rule codes fork input` gives both packages the same input, made from a seed by `Tests/Same Input`, and finds the differences listed below and no other.

## What differs from swift-extras-base64 1.2.0

- input `a character after padding`: refused here, as in `AA=A` with `omitPaddingCharacter` or without it. The original reads it as two bytes, one of which the text does not hold.
- input `padding cut short`: with `omitPaddingCharacter`, a text such as `AB=` is refused here. The original reads it.
- input `white space or a plus sign in Base32`: refused here without `allowNullCharacters`. The original passes over them in the last group of 8 characters only. With the option both pass over them up to the padding.
- input `padding that completes no group`: Base32 text such as `MY=`, `MY=======` or `=` is refused here. The original reads it.
- input `a length no encoder writes`: Base32 text whose last group holds 1, 3 or 6 characters, such as `M`, is refused here. The original drops the bits that are left.
- input `another message`: where both refuse a Base64 text, `invalidCharacter` names here the byte that is not allowed. The original names the first byte of its group of 4.
- test `ExtrasBase64Tests.Base32Tests.base32DecodingArrayOfNulls()`: it reads 17 characters, a length that RFC 4648 does not produce (the last case above).

## Notice

The API names, tests and benchmarks come from swift-extras-base64, under the Apache License 2.0 in `LICENSE-APACHE`, with its notices in `NOTICE`. The files in `Sources` were changed: the original's codec is not in them.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the Apache 2.0 licence (`LICENSE-APACHE` and `NOTICE`).
