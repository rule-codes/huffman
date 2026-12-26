extension Huffman {
    public enum Completeness: Hashable, Sendable {
        case complete

        case incomplete

        case oversubscribed
    }
}

extension Huffman.Completeness {
    init(counts: [UInt32]) {
        let whole: UInt64 = 1 << UInt64(Huffman.longest)
        var sum: UInt64 = 0
        for (offset, count) in counts.enumerated() {
            sum += UInt64(count) << UInt64(Huffman.longest - 1 - offset)
        }
        self =
            if sum == whole {
                .complete
            } else if sum < whole {
                .incomplete
            } else {
                .oversubscribed
            }
    }
}
