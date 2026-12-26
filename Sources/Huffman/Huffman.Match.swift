extension Huffman {
    public struct Match: Hashable, Sendable {
        public let symbol: UInt16

        public let length: UInt8

        @usableFromInline
        init(symbol: UInt16, length: UInt8) {
            self.symbol = symbol
            self.length = length
        }
    }
}
