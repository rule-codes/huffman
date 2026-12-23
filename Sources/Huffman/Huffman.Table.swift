public import Bit_Pattern

extension Huffman {
    public struct Table: Hashable, Sendable {
        @usableFromInline
        private(set) var entries: [Entry]

        @usableFromInline
        let width: UInt32

        @usableFromInline
        let isReversed: Bool

        public init(_ code: Huffman.Code, order: Bit.Order) {
            let width = min(code.counts.count, Self.widest)
            entries = Self.empty(width: width)
            self.width = UInt32(width)
            isReversed = order == .lsb
            for symbol in code.symbols.reversed() {
                if let word = code[symbol] {
                    insert(symbol, word: word)
                }
            }
        }
    }
}

extension Huffman.Table {
    @inlinable
    public subscript(bits: UInt32) -> Huffman.Match? {
        var bits = bits
        var width = width
        var offset: UInt32 = 0
        while true {
            let index = isReversed ? bits & ((1 << width) - 1) : bits >> (32 - width)
            let entry = entries[Int(offset + index)]
            guard entry.width > 0 else {
                return entry.length > 0
                    ? Huffman.Match(
                        symbol: UInt16(truncatingIfNeeded: entry.value),
                        length: entry.length
                    ) : nil
            }
            bits = isReversed ? bits >> width : bits << width
            offset = entry.value
            width = UInt32(entry.width)
        }
    }
}

extension Huffman.Table {
    private static let widest = 10

    private static func empty(width: Int) -> [Entry] {
        [Entry](repeating: Entry(value: 0, length: 0, width: 0), count: 1 << width)
    }

    private mutating func insert(_ symbol: UInt16, word: Huffman.Word) {
        var offset = 0
        var width = Int(self.width)
        var rest = Int(word.length)
        while rest > width {
            rest -= width
            let field = Int(word.bits >> UInt32(rest)) & ((1 << width) - 1)
            let position = offset + index(field, width: width)
            if entries[position].width == 0 {
                let next = min(rest, Self.widest)
                entries[position] = Entry(
                    value: UInt32(entries.count),
                    length: 0,
                    width: UInt8(next)
                )
                entries += Self.empty(width: next)
            }
            offset = Int(entries[position].value)
            width = Int(entries[position].width)
        }
        let span = 1 << (width - rest)
        let first = (Int(word.bits) & ((1 << rest) - 1)) * span
        for field in first..<(first + span) {
            entries[offset + index(field, width: width)] = Entry(
                value: UInt32(symbol),
                length: word.length,
                width: 0
            )
        }
    }

    private func index(_ field: Int, width: Int) -> Int {
        guard isReversed else { return field }
        var field = field
        var reversed = 0
        for _ in 0..<width {
            reversed = reversed << 1 | field & 1
            field >>= 1
        }
        return reversed
    }
}
