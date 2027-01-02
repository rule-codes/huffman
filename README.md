# huffman

Canonical, length-limited Huffman codes as a value.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/huffman", branch: "main")`
- `.product(name: "Huffman", package: "huffman")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Huffman` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Huffman

- `Huffman` (enum)
- `Huffman.Code` (struct)
- `Huffman.Completeness` (enum)
- `Huffman.Error` (enum)
- `Huffman.Length` (struct)
- `Huffman.Lengths` (struct)
- `Huffman.Match` (struct)
- `Huffman.Ones` (enum)
- `Huffman.Table` (struct)
- `Huffman.Word` (struct)
