extension Huffman {
    @frozen public struct Length: Hashable, Sendable {
        public let bits: UInt8

        @usableFromInline
        init(unchecked bits: UInt8) {
            self.bits = bits
        }
    }
}

extension Huffman.Length {
    public static let longest = Self(unchecked: 32)

    public init(bits: UInt8) throws(Huffman.Error) {
        guard bits <= Self.longest.bits else { throw .length(bits) }
        self.init(unchecked: bits)
    }

    @inlinable
    public init(clamping bits: some Swift.BinaryInteger) {
        self.init(unchecked: min(UInt8(clamping: bits), 32))
    }
}

extension Huffman.Length: Comparable {
    @inlinable
    public static func < (left: Self, right: Self) -> Bool { left.bits < right.bits }
}

extension Huffman.Length: ExpressibleByIntegerLiteral {
    @inlinable
    public init(integerLiteral bits: UInt8) {
        precondition(bits <= 32, "a Huffman code word is at most 32 bits long")
        self.init(unchecked: bits)
    }
}
