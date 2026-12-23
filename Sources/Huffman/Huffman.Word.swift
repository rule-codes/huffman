extension Huffman {
    public struct Word: Hashable, Sendable {
        public let bits: UInt32

        public let length: UInt8
    }
}
