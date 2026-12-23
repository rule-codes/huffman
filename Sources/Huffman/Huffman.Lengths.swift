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

        var symbols = frequencies.indices.filter { frequencies[$0] > 0 }
        symbols.sort { (frequencies[$0], $0) < (frequencies[$1], $1) }

        let spare = ones == .reserved && !symbols.isEmpty ? 1 : 0
        let weights = [UInt128](repeating: 0, count: spare) + symbols.map { UInt128(frequencies[$0]) }
        guard weights.isEmpty || limit > 0, weights.count <= 1 << Int(limit) else {
            throw .limit(limit)
        }

        var values = [UInt8](repeating: 0, count: frequencies.count)
        let depths = Self.depths(weights: weights, limit: Int(limit))
        for (symbol, depth) in zip(symbols, depths.dropFirst(spare)) {
            values[symbol] = depth
        }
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
    private static func depths(weights: [UInt128], limit: Int) -> [UInt8] {
        guard weights.count > 1 else { return weights.map { _ in 1 } }

        let taken = 2 * weights.count - 2
        var levels = [weights.map { _ in true }]
        var row = weights
        for _ in 1..<min(limit, weights.dropFirst().count) {
            let merged = Self.merge(weights, packages: Self.packages(row), count: taken)
            row = merged.weights
            levels.append(merged.leaves)
        }

        var depths = [UInt8](repeating: 0, count: weights.count)
        var remaining = taken
        for level in levels.reversed() {
            let leaves = level.prefix(remaining).count { $0 }
            for index in 0..<leaves {
                depths[index] += 1
            }
            remaining = 2 * (remaining - leaves)
        }
        return depths
    }

    private static func packages(_ row: [UInt128]) -> [UInt128] {
        stride(from: 1, to: row.count, by: 2).map { row[$0 - 1] + row[$0] }
    }

    private static func merge(
        _ weights: [UInt128],
        packages: [UInt128],
        count: Int
    ) -> (weights: [UInt128], leaves: [Bool]) {
        var merged: [UInt128] = []
        var leaves: [Bool] = []
        merged.reserveCapacity(count)
        leaves.reserveCapacity(count)
        var weight = 0
        var package = 0
        while merged.count < count, weight < weights.count || package < packages.count {
            let isLeaf =
                package == packages.count
                || weight < weights.count && weights[weight] <= packages[package]
            merged.append(isLeaf ? weights[weight] : packages[package])
            leaves.append(isLeaf)
            if isLeaf { weight += 1 } else { package += 1 }
        }
        return (merged, leaves)
    }
}
