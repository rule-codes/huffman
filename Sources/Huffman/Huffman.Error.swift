extension Huffman {
    public enum Error: Swift::Error, Hashable {
        case length(UInt8)

        case limit(UInt8)

        case symbols

        case duplicate(UInt16)

        case oversubscribed
    }
}
