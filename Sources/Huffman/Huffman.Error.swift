extension Huffman {
    public enum Error: Swift::Error, Hashable {
        case length(UInt8)

        case limit(Huffman.Length)

        case symbols

        case duplicate(UInt16)

        case oversubscribed
    }
}
