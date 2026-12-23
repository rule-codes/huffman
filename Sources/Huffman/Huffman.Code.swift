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
        let symbols = values.indices
            .filter { values[$0] > 0 }
            .sorted { (values[$0], $0) < (values[$1], $1) }
        try self.init(counts: lengths.counts, symbols: symbols.map { UInt16($0) })
    }

    public subscript(symbol: UInt16) -> Huffman.Word? {
        Int(symbol) < words.count ? words[Int(symbol)] : nil
    }

    public var completeness: Huffman.Completeness {
        Huffman.Completeness(counts: counts)
    }
}
