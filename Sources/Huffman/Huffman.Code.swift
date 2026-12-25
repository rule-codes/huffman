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
            while counts.last == 0 { counts.removeLast() }
            guard counts.count <= Huffman.longest else {
                throw .length(UInt8(clamping: counts.count))
            }
            let symbols = Array(symbols)
            guard counts.reduce(0, { $0 + UInt64($1) }) == UInt64(symbols.count) else {
                throw .symbols
            }
            guard Huffman.Completeness(counts: counts) != .oversubscribed else {
                throw .oversubscribed
            }

            var words = [Word?](repeating: nil, count: symbols.max().map { Int($0) + 1 } ?? 0)
            var next: UInt64 = 0
            var remaining = symbols[...]
            for (offset, count) in counts.enumerated() {
                next <<= 1
                for symbol in remaining.prefix(Int(count)) {
                    guard words[Int(symbol)] == nil else { throw .duplicate(symbol) }
                    words[Int(symbol)] = Word(
                        bits: UInt32(next),
                        length: UInt8(offset + 1)
                    )
                    next += 1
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
        var codes = InlineArray<33, UInt64>(repeating: 0)
        var total = 0
        var code: UInt64 = 0
        for (offset, count) in counts.enumerated() {
            code <<= 1
            places[offset + 1] = total
            codes[offset + 1] = code
            total += Int(count)
            code += UInt64(count)
        }

        let end = values.lastIndex { $0 > 0 }.map { $0 + 1 } ?? 0
        var symbols = [UInt16](repeating: 0, count: total)
        var words = [Huffman.Word?](repeating: nil, count: end)
        for symbol in 0..<end where values[symbol] > 0 {
            let length = Int(values[symbol])
            symbols[places[length]] = UInt16(symbol)
            places[length] += 1
            words[symbol] = Huffman.Word(bits: UInt32(codes[length]), length: values[symbol])
            codes[length] += 1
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
