public import Bit_Pattern

extension Huffman {
    public struct Table: Hashable, Sendable {
        @usableFromInline
        var entries: [Entry]

        @usableFromInline
        let width: UInt32

        @usableFromInline
        let shift: UInt32

        @usableFromInline
        let mask: UInt32

        @usableFromInline
        let isReversed: Bool

        public init(_ code: Huffman.Code, order: Bit.Order) {
            let width = min(code.counts.count, Self.widest)
            entries = Self.empty(width: width)
            self.width = UInt32(truncatingIfNeeded: width)
            isReversed = order == .lsb
            shift = order == .lsb ? 0 : 32 &- UInt32(truncatingIfNeeded: width)
            mask = (1 << UInt32(truncatingIfNeeded: width)) &- 1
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
        let entry = entries[Int(truncatingIfNeeded: (bits &>> shift) & mask)]
        return entry.width == 0 ? entry.match : match(bits, beyond: entry)
    }

    @usableFromInline
    func match(_ bits: UInt32, beyond link: Entry) -> Huffman.Match? {
        var bits = bits
        var width = width
        var entry = link
        while entry.width > 0 {
            bits = isReversed ? bits >> width : bits << width
            width = UInt32(entry.width)
            let index = isReversed ? bits & ((1 << width) - 1) : bits >> (32 - width)
            entry = entries[Int(entry.value + index)]
        }
        return entry.match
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
            rest &-= width
            let field = Int(word.bits >> rest) & ((1 << width) &- 1)
            let position = offset &+ index(field, width: width)
            if entries[position].width == 0 {
                let next = min(rest, Self.widest)
                entries[position] = Entry(
                    value: UInt32(truncatingIfNeeded: entries.count),
                    length: 0,
                    width: UInt8(truncatingIfNeeded: next)
                )
                entries += Self.empty(width: next)
            }
            offset = Int(entries[position].value)
            width = Int(entries[position].width)
        }
        let span = 1 << (width &- rest)
        let first = Int(word.bits & ((1 << rest) &- 1)) &* span
        for step in 0..<span {
            entries[offset &+ index(first &+ step, width: width)] = Entry(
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
        var left = width
        while left > 0 {
            left -= 1
            reversed = reversed << 1 | field & 1
            field >>= 1
        }
        return reversed
    }
}
