import Huffman
import Random
import Testing

@Suite struct `Huffman.Lengths Tests` {
    @Test func `the classic frequencies get their known lengths`() throws {
        let lengths = try Huffman.Lengths(frequencies: [45, 13, 12, 16, 9, 5], limit: 15)
        #expect(lengths.values == [1, 3, 3, 3, 4, 4])
    }

    @Test func `a limit shortens the longest word`() throws {
        let frequencies: [UInt64] = [1, 1, 2, 3, 5, 8]
        #expect(try Huffman.Lengths(frequencies: frequencies, limit: 15).values == [5, 5, 4, 3, 2, 1])
        #expect(try Huffman.Lengths(frequencies: frequencies, limit: 3).values == [3, 3, 3, 3, 2, 2])
    }

    @Test func `no symbol has no word`() throws {
        #expect(try Huffman.Lengths(frequencies: [], limit: 15).values.isEmpty)
        #expect(try Huffman.Lengths(frequencies: [0, 0, 0], limit: 15).values == [0, 0, 0])
        #expect(try Huffman.Lengths(frequencies: [0, 0], limit: 0).values == [0, 0])
    }

    @Test func `one symbol has a word of one bit`() throws {
        #expect(try Huffman.Lengths(frequencies: [0, 7, 0], limit: 15).values == [0, 1, 0])
    }

    @Test func `the greatest frequencies do not overflow`() throws {
        let frequencies = [UInt64](repeating: .max, count: 300)
        let lengths = try Huffman.Lengths(frequencies: frequencies, limit: 9)
        #expect(lengths.values.count { $0 == 8 } == 212)
        #expect(lengths.values.count { $0 == 9 } == 88)
    }

    @Test func `the greatest alphabet of the greatest frequencies fills 16 bits, and one word less where ones are reserved`() throws {
        let frequencies = [UInt64](repeating: .max, count: 65_536)
        for limit in [16, 32] as [Huffman.Length] {
            let lengths = try Huffman.Lengths(frequencies: frequencies, limit: limit)
            #expect(lengths.values.allSatisfy { $0 == 16 })
        }
        let reserved = try Huffman.Lengths(frequencies: frequencies, limit: 32, ones: .reserved)
        #expect(reserved.completeness == .incomplete)
        #expect(reserved.values.count { $0 == 16 } == 65_535)
        #expect(reserved.values.count { $0 == 17 } == 1)
    }

    @Test func `doubling frequencies need the longest word there is`() throws {
        let frequencies = (0..<33).map { UInt64(1) << UInt64($0) }
        let lengths = try Huffman.Lengths(frequencies: frequencies, limit: 32)
        #expect(lengths.values == [32] + (1...32).reversed().map { Huffman.Length(clamping: $0) })
        #expect(try Huffman.Lengths([Huffman.Length](repeating: 0, count: 65_536)).values.count == 65_536)
    }

    @Test func `as many symbols as the limit has words fit`() throws {
        #expect(try Huffman.Lengths(frequencies: [1, 1, 1, 1], limit: 2).values == [2, 2, 2, 2])
    }

    @Test func `a limit that is too small or too great is refused`() {
        #expect(throws: Huffman.Error.limit(2)) {
            try Huffman.Lengths(frequencies: [1, 1, 1, 1, 1], limit: 2)
        }
        #expect(throws: Huffman.Error.limit(0)) {
            try Huffman.Lengths(frequencies: [1], limit: 0)
        }
        #expect(throws: Huffman.Error.length(33)) {
            try Huffman.Lengths(frequencies: [1], limit: Huffman.Length(bits: 33))
        }
    }

    @Test func `a length over 32 and an alphabet over 65536 are refused`() {
        #expect(throws: Huffman.Error.length(33)) { try Huffman.Lengths([1, Huffman.Length(bits: 33)]) }
        #expect(throws: Huffman.Error.symbols) {
            try Huffman.Lengths(repeatElement(0, count: 65_537))
        }
        #expect(throws: Huffman.Error.symbols) {
            try Huffman.Lengths(frequencies: repeatElement(0, count: 65_537), limit: 15)
        }
    }

    @Test func `random frequencies fill Kraft's sum within the limit`() throws {
        var random = Random.Splitmix64(seed: 1951)
        for _ in 0..<400 {
            let count = Int.random(in: 2...300, using: &random)
            let frequencies = (0..<count).map { _ in
                UInt64(1) << UInt64.random(in: 0...40, using: &random)
            }
            let limit = Huffman.Length(clamping: Int.random(in: 9...16, using: &random))
            let lengths = try Huffman.Lengths(frequencies: frequencies, limit: limit)
            #expect(lengths.values.allSatisfy { (1...limit).contains($0) })
            #expect(lengths.values.reduce(0) { $0 + (1 << (16 - Int($1.bits))) } == 1 << 16)
        }
    }

    @Test func `the cost is the least of every possible code`() throws {
        var random = Random.Splitmix64(seed: 81)
        for _ in 0..<150 {
            let count = Int.random(in: 2...6, using: &random)
            let limit = Int.random(in: 3...5, using: &random)
            let frequencies = (0..<count).map { _ in UInt64.random(in: 1...60, using: &random) }
            for ones in [Huffman.Ones.available, .reserved] {
                let lengths = try Huffman.Lengths(
                    frequencies: frequencies,
                    limit: Huffman.Length(clamping: limit),
                    ones: ones
                )
                let cost = zip(frequencies, lengths.values).reduce(0) { $0 + $1.0 * UInt64($1.1.bits) }
                let room = (1 << limit) - (ones == .reserved ? 1 : 0)
                #expect(cost == least(frequencies[...], limit: limit, room: room))
            }
        }
    }

    private func least(_ frequencies: ArraySlice<UInt64>, limit: Int, room: Int) -> UInt64? {
        guard let first = frequencies.first else { return 0 }
        var best: UInt64?
        for length in 1...limit where 1 << (limit - length) <= room {
            let rest = least(
                frequencies.dropFirst(),
                limit: limit,
                room: room - (1 << (limit - length))
            )
            if let rest {
                best = min(best ?? .max, rest + first * UInt64(length))
            }
        }
        return best
    }
}
