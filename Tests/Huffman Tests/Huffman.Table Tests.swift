import Bit_Pattern
import Huffman
import Random
import Testing

@Suite struct `Huffman.Table Tests` {
    @Test func `the first bit is the highest or the lowest`() throws {
        let code = try Huffman.Code(Huffman.Lengths([3, 3, 3, 3, 3, 2, 4, 4]))
        let high = Huffman.Table(code, order: .msb)
        #expect(high[0b1110 << 28]?.symbol == 6)
        #expect(high[0b1110 << 28]?.length == 4)
        let low = Huffman.Table(code, order: .lsb)
        #expect(low[0b0111]?.symbol == 6)
        #expect(low[0b0111]?.length == 4)
    }

    @Test func `no symbol, one symbol and a word that is unused`() throws {
        for order in Bit.Order.allCases {
            let none = Huffman.Table(try Huffman.Code(Huffman.Lengths([])), order: order)
            #expect(none[0] == nil && none[.max] == nil)
            let one = Huffman.Table(try Huffman.Code(Huffman.Lengths([0, 1])), order: order)
            #expect(one[0]?.symbol == 1)
            #expect(one[0]?.length == 1)
            #expect(one[.max] == nil)
        }
    }

    @Test func `words up to 32 bits are found`() throws {
        try check(Huffman.Code(Huffman.Lengths((1...32).map { Huffman.Length(clamping: $0) } + [32])), bits: [])
    }

    @Test func `the greatest alphabet is found at every word`() throws {
        let code = try Huffman.Code(Huffman.Lengths(repeatElement(16, count: 65_536)))
        let table = Huffman.Table(code, order: .msb)
        #expect((0...UInt16.max).allSatisfy { table[UInt32($0) << 16 | 0xFFFF]?.symbol == $0 })
    }

    @Test func `a table finds what a search through the words finds`() throws {
        var random = Random.Splitmix64(seed: 322)
        for round in 0..<60 {
            let count = Int.random(in: 1...300, using: &random)
            let frequencies = (0..<count).map { _ in
                UInt64(1) << UInt64.random(in: 0...40, using: &random)
            }
            let lengths = try Huffman.Lengths(
                frequencies: frequencies,
                limit: Huffman.Length(clamping: Int.random(in: 9...32, using: &random)),
                ones: round.isMultiple(of: 2) ? .available : .reserved
            )
            let kept = lengths.values.enumerated().map { $0.offset % 7 == 3 ? 0 : $0.element }
            let bits = (0..<100).map { _ in UInt32.random(in: 0 ... .max, using: &random) }
            try check(Huffman.Code(lengths), bits: bits)
            try check(Huffman.Code(Huffman.Lengths(kept)), bits: bits)
        }
    }

    private func check(_ code: Huffman.Code, bits: [UInt32]) {
        let high = Huffman.Table(code, order: .msb)
        let low = Huffman.Table(code, order: .lsb)
        let words = code.symbols.compactMap { symbol in code[symbol].map { (symbol, $0) } }
        for (symbol, word) in words {
            let first = word.bits << (32 - UInt32(word.length))
            let last = first | ((1 << (32 - UInt32(word.length))) - 1)
            for bits in [first, last] {
                #expect(high[bits]?.symbol == symbol)
                #expect(high[bits]?.length == word.length)
                #expect(low[reversed(bits)] == high[bits])
            }
        }
        for bits in bits {
            let found = words.first { $0.1.bits == bits >> (32 - UInt32($0.1.length)) }
            #expect(high[bits]?.symbol == found?.0)
            #expect(high[bits]?.length == found?.1.length)
            #expect(low[reversed(bits)] == high[bits])
        }
    }

    private func reversed(_ bits: UInt32) -> UInt32 {
        (0..<32).reduce(0) { $0 | (bits >> UInt32($1) & 1) << UInt32(31 - $1) }
    }
}
