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
