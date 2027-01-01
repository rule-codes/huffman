extension Huffman {
    public enum Completeness: Hashable, Sendable {
        case complete

        case incomplete

        case oversubscribed
    }
}

extension Huffman.Completeness {
    init(counts: [UInt32]) {
        let whole: UInt64 = 1 << UInt64(Huffman.Length.longest.bits)
        var sum: UInt64 = 0
        var share = whole
        for count in counts {
            share >>= 1
            sum &+= UInt64(count) &* share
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
