extension Huffman {
    public struct Code: Hashable, Sendable {
        public let counts: [UInt32]

        public let symbols: [UInt16]

        private let words: [Word?]

        public init(
            counts: some Swift.Sequence<UInt32>,
            symbols: some Swift.Sequence<UInt16>
        ) throws(Huffman.Error) {
            var counts = Array(counts)
            while counts.last == 0 { _ = counts.popLast() }
            guard counts.count <= Int(Huffman.Length.longest.bits) else {
                throw .length(UInt8(clamping: counts.count))
            }
            let symbols = Array(symbols)
            guard counts.reduce(0, { $0 &+ UInt64($1) }) == UInt64(symbols.count) else {
                throw .symbols
            }
            guard Huffman.Completeness(counts: counts) != .oversubscribed else {
                throw .oversubscribed
            }

            var words = [Word?](repeating: nil, count: symbols.max().map { Int($0) + 1 } ?? 0)
            var next: UInt64 = 0
            var remaining = symbols[...]
            var length: UInt8 = 0
            for count in counts {
                length &+= 1
                next <<= 1
                for symbol in remaining.prefix(Int(count)) {
                    guard words[Int(symbol)] == nil else { throw .duplicate(symbol) }
                    words[Int(symbol)] = Word(bits: UInt32(truncatingIfNeeded: next), length: length)
                    next &+= 1
                }
                remaining = remaining.dropFirst(Int(count))
            }

            self.counts = counts
            self.symbols = symbols
            self.words = words
        }
    }
}

extension Huffman.Code {
    public init(_ lengths: Huffman.Lengths) throws(Huffman.Error) {
        let values = lengths.values
        let counts = lengths.counts
        guard Huffman.Completeness(counts: counts) != .oversubscribed else {
            throw .oversubscribed
        }

        var places = InlineArray<33, Int>(repeating: 0)
        var shifts = InlineArray<33, UInt32>(repeating: 0)
        var total = 0
        var code: UInt32 = 0
        var level = 0
        for count in counts {
            level &+= 1
            code <<= 1
            places[level] = total
            shifts[level] = code &- UInt32(truncatingIfNeeded: total)
            total &+= Int(count)
            code &+= count
        }

        let end = values.lastIndex { $0 > 0 }.map { $0 &+ 1 } ?? 0
        var symbols = [UInt16](repeating: 0, count: total)
        var words = [Huffman.Word?](repeating: nil, count: end)
        for (symbol, length) in values.enumerated() where length > 0 {
            let slot = Int(length.bits)
            let place = places[slot]
            let bits = UInt32(truncatingIfNeeded: place) &+ shifts[slot]
            symbols[place] = UInt16(truncatingIfNeeded: symbol)
            words[symbol] = Huffman.Word(bits: bits, length: length.bits)
            places[slot] = place &+ 1
        }

        self.counts = counts
        self.symbols = symbols
        self.words = words
    }

    public subscript(symbol: UInt16) -> Huffman.Word? {
        Int(symbol) < words.count ? words[Int(symbol)] : nil
    }

    public var completeness: Huffman.Completeness {
        Huffman.Completeness(counts: counts)
    }
}
