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

        var symbols: [Int] = []
        symbols.reserveCapacity(frequencies.count)
        for symbol in frequencies.indices where frequencies[symbol] > 0 {
            symbols.append(symbol)
        }
        symbols.sort { (frequencies[$0], $0) < (frequencies[$1], $1) }

        let spare = ones == .reserved && !symbols.isEmpty ? 1 : 0
        var weights: [UInt128] = []
        weights.reserveCapacity(spare + symbols.count)
        weights.append(contentsOf: repeatElement(0, count: spare))
        for symbol in symbols {
            weights.append(UInt128(frequencies[symbol]))
        }
        guard weights.isEmpty || limit > 0, weights.count <= 1 << Int(limit) else {
            throw .limit(limit)
        }

        var values = [UInt8](repeating: 0, count: frequencies.count)
        Self.deepen(&values, of: symbols, spare: spare, weights: weights, limit: Int(limit))
        self.values = values
    }

    public var completeness: Huffman.Completeness {
        Huffman.Completeness(counts: counts)
    }

    var counts: [UInt32] {
        var counts = [UInt32](repeating: 0, count: Int(values.max() ?? 0))
        for value in values where value > 0 {
            counts[Int(value) - 1] += 1
        }
        return counts
    }
}

extension Huffman.Lengths {
    private static func deepen(
        _ values: inout [UInt8],
        of symbols: [Int],
        spare: Int,
        weights: [UInt128],
        limit: Int
    ) {
        guard weights.count > 1 else {
            for symbol in symbols { values[symbol] = 1 }
            return
        }

        let taken = 2 * weights.count - 2
        let levels = max(1, min(limit, weights.dropLast().count))
        var isLeaf = [Bool](repeating: false, count: levels * taken)
        for index in weights.indices.prefix(taken) { isLeaf[index] = true }

        var rows = [UInt128](repeating: 0, count: 2 * taken)
        var length = min(weights.count, taken)
        for index in 0..<length { rows[index] = weights[index] }
        var row = 0
        for level in 1..<levels {
            let next = taken - row
            let packages = length / 2
            var weight = 0
            var package = 0
            var merged = 0
            while merged < taken, weight < weights.count || package < packages {
                let joined =
                    package < packages ? rows[row + 2 * package] + rows[row + 2 * package + 1] : 0
                if package == packages || weight < weights.count && weights[weight] <= joined {
                    rows[next + merged] = weights[weight]
                    isLeaf[level * taken + merged] = true
                    weight += 1
                } else {
                    rows[next + merged] = joined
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
            for index in 0..<remaining where isLeaf[level * taken + index] {
                leaves += 1
            }
            for index in spare..<max(spare, leaves) {
                values[symbols[index - spare]] += 1
            }
            remaining = 2 * (remaining - leaves)
        }
    }
}
