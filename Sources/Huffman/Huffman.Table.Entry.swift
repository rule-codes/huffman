extension Huffman.Table {
    @usableFromInline
    struct Entry: Hashable, Sendable {
        @usableFromInline
        var value: UInt32

        @usableFromInline
        var length: UInt8

        @usableFromInline
        var width: UInt8
    }
}

extension Huffman.Table.Entry {
    @inlinable
    var match: Huffman.Match? {
        length > 0 ? Huffman.Match(symbol: UInt16(truncatingIfNeeded: value), length: length) : nil
    }
}
