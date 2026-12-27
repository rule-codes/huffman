extension Huffman {
    public struct Lengths: Hashable, Sendable {
        public let values: [UInt8]

        public init(_ values: some Swift.Sequence<UInt8>) throws(Huffman.Error) {
            let values = Array(values)
            guard values.count <= Huffman.largest else { throw .symbols }
            for value in values where value > Huffman.longest {
                throw .length(value)
            }
            self.values = values
        }
    }
}

extension Huffman.Lengths {
    public init(
        frequencies: some Swift.Sequence<UInt64>,
        limit: UInt8,
        ones: Huffman.Ones = .available
    ) throws(Huffman.Error) {
        let frequencies = Array(frequencies)
        guard frequencies.count <= Huffman.largest else { throw .symbols }
        guard limit <= Huffman.longest else { throw .limit(limit) }

        var ranked: [(frequency: UInt64, symbol: Int)] = []
        ranked.reserveCapacity(frequencies.count)
        for (symbol, frequency) in frequencies.enumerated() where frequency > 0 {
            ranked.append((frequency, symbol))
        }
        ranked.sort { $0 < $1 }

        let spare = ones == .reserved && !ranked.isEmpty ? 1 : 0
        var weights: [UInt128] = []
        weights.reserveCapacity(ranked.count &+ spare)
        if spare > 0 { weights.append(0) }
        for entry in ranked { weights.append(UInt128(entry.frequency)) }
        guard weights.isEmpty || limit > 0, UInt64(truncatingIfNeeded: weights.count) <= 1 << UInt64(limit) else {
            throw .limit(limit)
        }

        var values = [UInt8](repeating: 0, count: frequencies.count)
        Self.deepen(&values, of: ranked, spare: spare, weights: weights, limit: Int(limit))
        self.values = values
    }

    public var completeness: Huffman.Completeness {
        Huffman.Completeness(counts: counts)
    }

    var counts: [UInt32] {
        var counts = [UInt32](repeating: 0, count: Int(values.max() ?? 0))
        for value in values where value > 0 {
            counts[Int(value) &- 1] &+= 1
        }
        return counts
    }
}

extension Huffman.Lengths {
    private static func deepen(
        _ values: inout [UInt8],
        of ranked: [(frequency: UInt64, symbol: Int)],
        spare: Int,
        weights: [UInt128],
        limit: Int
    ) {
        guard weights.count > 1 else {
            for entry in ranked { values[entry.symbol] = 1 }
            return
        }

        let taken = 2 &* weights.count &- 2
        let levels = max(1, min(limit, weights.dropLast().count))
        var isLeaf = [Bool](repeating: false, count: levels &* taken)
        var rows = [UInt128](repeating: 0, count: 2 &* taken)
        var length = min(weights.count, taken)
        for (index, weight) in weights.prefix(length).enumerated() {
            rows[index] = weight
            isLeaf[index] = true
        }
        var row = 0
        for level in 1..<levels {
            let next = taken &- row
            let packages = length / 2
            var weight = 0
            var package = 0
            var merged = 0
            while merged < taken, weight < weights.count || package < packages {
                let single = weight < weights.count ? weights[weight] : .max
                let first = row &+ 2 &* package
                let joined = package < packages ? rows[first] &+ rows[first &+ 1] : .max
                rows[next &+ merged] = min(single, joined)
                if single <= joined {
                    isLeaf[level &* taken &+ merged] = true
                    weight += 1
                } else {
                    package += 1
                }
                merged += 1
            }
            row = next
            length = merged
        }

        var remaining = taken
        for level in (0..<levels).reversed() {
            var leaves = 0
            for index in 0..<remaining where isLeaf[level &* taken &+ index] {
                leaves += 1
            }
            for entry in ranked.prefix(max(0, leaves &- spare)) {
                values[entry.symbol] &+= 1
            }
            remaining = 2 &* (remaining &- leaves)
        }
    }
}
