import Huffman
import Random
import Testing

@Suite struct `Huffman.Ones Tests` {
    @Test func `reserved keeps the word of only one-bits unused`() throws {
        let frequencies: [UInt64] = [1, 1, 1, 1]
        let available = try Huffman.Code(Huffman.Lengths(frequencies: frequencies, limit: 16))
        #expect(available[3]?.bits == 0b11)
        let reserved = try Huffman.Code(
            Huffman.Lengths(frequencies: frequencies, limit: 16, ones: .reserved)
        )
        #expect((0..<4).map { reserved[$0]?.length } == [3, 2, 2, 2])
        #expect((0..<4).map { reserved[$0]?.bits } == [0b110, 0b00, 0b01, 0b10])
    }

    @Test func `one symbol and no symbol`() throws {
        let one = try Huffman.Lengths(frequencies: [0, 9], limit: 16, ones: .reserved)
        #expect(one.values == [0, 1])
        #expect(try Huffman.Code(one)[1]?.bits == 0)
        #expect(try Huffman.Lengths(frequencies: [0], limit: 16, ones: .reserved).values == [0])
    }

    @Test func `the unused word counts under the limit`() {
        #expect(throws: Huffman.Error.limit(2)) {
            try Huffman.Lengths(frequencies: [1, 1, 1, 1], limit: 2, ones: .reserved)
        }
    }

    @Test func `no word of a random code is only one-bits`() throws {
        var random = Random.Splitmix64(seed: 10918)
        for _ in 0..<200 {
            let count = Int.random(in: 1...256, using: &random)
            let frequencies = (0..<count).map { _ in
                UInt64(1) << UInt64.random(in: 0...30, using: &random)
            }
            let lengths = try Huffman.Lengths(frequencies: frequencies, limit: 16, ones: .reserved)
            let code = try Huffman.Code(lengths)
            #expect(code.completeness == .incomplete)
            #expect(code.symbols.count == count)
            #expect(
                code.symbols.compactMap { code[$0] }.allSatisfy {
                    $0.length <= 16 && $0.bits != (1 << UInt32($0.length)) - 1
                }
            )
        }
    }
}
