import Huffman
import Testing

@Suite struct `Huffman.Code Tests` {
    @Test func `the example of RFC 1951 section 3.2.2`() throws {
        let code = try Huffman.Code(Huffman.Lengths([3, 3, 3, 3, 3, 2, 4, 4]))
        #expect(
            (0..<8).map { text(code[$0]) }
                == ["010", "011", "100", "101", "110", "00", "1110", "1111"]
        )
        #expect(code.counts == [0, 1, 5, 2])
        #expect(code.symbols == [5, 0, 1, 2, 3, 4, 6, 7])
    }

    @Test func `the fixed literal code of RFC 1951 section 3.2.6`() throws {
        let code = try Huffman.Code(
            Huffman.Lengths(
                [Huffman.Length](repeating: 8, count: 144) + [Huffman.Length](repeating: 9, count: 112)
                    + [Huffman.Length](repeating: 7, count: 24) + [Huffman.Length](repeating: 8, count: 8)
            )
        )
        #expect(
            [0, 143, 144, 255, 256, 279, 280, 287].map { text(code[$0]) } == [
                "00110000", "10111111", "110010000", "111111111",
                "0000000", "0010111", "11000000", "11000111",
            ]
        )
    }

    @Test func `table K.3 of T.81, luminance DC`() throws {
        let code = try Huffman.Code(
            counts: [0, 1, 5, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0],
            symbols: 0..<12
        )
        #expect(
            (0..<12).map { text(code[$0]) } == [
                "00", "010", "011", "100", "101", "110", "1110", "11110",
                "111110", "1111110", "11111110", "111111110",
            ]
        )
    }

    @Test func `table K.4 of T.81, chrominance DC`() throws {
        let code = try Huffman.Code(
            counts: [0, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0],
            symbols: 0..<12
        )
        #expect(
            (0..<12).map { text(code[$0]) } == [
                "00", "01", "10", "110", "1110", "11110", "111110", "1111110",
                "11111110", "111111110", "1111111110", "11111111110",
            ]
        )
    }

    @Test func `table K.5 of T.81, luminance AC`() throws {
        let code = try Huffman.Code(
            counts: [0, 2, 1, 3, 3, 2, 4, 3, 5, 5, 4, 4, 0, 0, 1, 125],
            symbols: coefficients([
                0x01, 0x02, 0x03, 0x00, 0x04, 0x11, 0x05, 0x12, 0x21, 0x31, 0x41, 0x06, 0x13,
                0x51, 0x61, 0x07, 0x22, 0x71, 0x14, 0x32, 0x81, 0x91, 0xA1, 0x08, 0x23, 0x42,
                0xB1, 0xC1, 0x15, 0x52, 0xD1, 0xF0, 0x24, 0x33, 0x62, 0x72, 0x82,
            ])
        )
        #expect(
            [0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08].map { text(code[$0]) } == [
                "1010", "00", "01", "100", "1011", "11010", "1111000", "11111000", "1111110110",
            ]
        )
        #expect(
            [0x09, 0x0A, 0x82, 0xF0, 0xFA].map { text(code[$0]) } == [
                "1111111110000010", "1111111110000011", "111111111000000",
                "11111111001", "1111111111111110",
            ]
        )
    }

    @Test func `table K.6 of T.81, chrominance AC`() throws {
        let code = try Huffman.Code(
            counts: [0, 2, 1, 2, 4, 4, 3, 4, 7, 5, 4, 4, 0, 1, 2, 119],
            symbols: coefficients([
                0x00, 0x01, 0x02, 0x03, 0x11, 0x04, 0x05, 0x21, 0x31, 0x06, 0x12, 0x41, 0x51,
                0x07, 0x61, 0x71, 0x13, 0x22, 0x32, 0x81, 0x08, 0x14, 0x42, 0x91, 0xA1, 0xB1,
                0xC1, 0x09, 0x23, 0x33, 0x52, 0xF0, 0x15, 0x62, 0x72, 0xD1, 0x0A, 0x16, 0x24,
                0x34, 0xE1, 0x25, 0xF1,
            ])
        )
        #expect(
            [0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08].map { text(code[$0]) } == [
                "00", "01", "100", "1010", "11000", "11001", "111000", "1111000", "111110100",
            ]
        )
        #expect(
            [0xE1, 0xF0, 0xFA].map { text(code[$0]) }
                == ["11111111100000", "1111111010", "1111111111111110"]
        )
    }

    @Test func `the order of the symbols decides within one length`() throws {
        let code = try Huffman.Code(counts: [0, 3], symbols: [7, 2, 5])
        #expect([7, 2, 5].map { text(code[$0]) } == ["00", "01", "10"])
        #expect(code[3] == nil && code[8] == nil)
    }

    @Test func `no symbol, one symbol and the longest word`() throws {
        #expect(try Huffman.Code(Huffman.Lengths([0, 0])).symbols.isEmpty)
        #expect(try text(Huffman.Code(Huffman.Lengths([0, 1]))[1]) == "0")
        let code = try Huffman.Code(Huffman.Lengths((1...32).map { Huffman.Length(clamping: $0) } + [32]))
        #expect(code[32]?.bits == .max)
        #expect(code[32]?.length == 32)
    }

    @Test func `counts of 32 lengths are a code, and no count is the empty code`() throws {
        let long = try Huffman.Code(counts: repeatElement(0, count: 31) + [1], symbols: [4])
        #expect(long[4]?.bits == 0 && long[4]?.length == 32)
        let empty = try Huffman.Code(counts: [], symbols: [])
        #expect(empty.symbols.isEmpty && empty[0] == nil)
    }

    @Test func `the greatest alphabet has a word for every symbol`() throws {
        let code = try Huffman.Code(Huffman.Lengths(repeatElement(16, count: 65_536)))
        #expect(code.completeness == .complete)
        #expect((0...UInt16.max).allSatisfy { code[$0]?.bits == UInt32($0) })
        #expect(try Huffman.Code(counts: code.counts, symbols: code.symbols) == code)
    }

    @Test func `the greatest counts are oversubscribed only once the symbols are there`() {
        #expect(throws: Huffman.Error.symbols) {
            try Huffman.Code(counts: repeatElement(.max, count: 32), symbols: [4])
        }
        #expect(throws: Huffman.Error.oversubscribed) {
            try Huffman.Code(counts: [3], symbols: 0..<3)
        }
    }

    @Test func `what is no code is refused`() {
        #expect(throws: Huffman.Error.oversubscribed) {
            try Huffman.Code(Huffman.Lengths([1, 1, 1]))
        }
        #expect(throws: Huffman.Error.symbols) { try Huffman.Code(counts: [1, 1], symbols: [4]) }
        #expect(throws: Huffman.Error.duplicate(4)) {
            try Huffman.Code(counts: [1, 1], symbols: [4, 4])
        }
        #expect(throws: Huffman.Error.length(33)) {
            try Huffman.Code(counts: repeatElement(0, count: 32) + [1], symbols: [4])
        }
    }

    private func text(_ word: Huffman.Word?) -> String {
        guard let word else { return "" }
        let digits = String(word.bits, radix: 2)
        return String(repeating: "0", count: Int(word.length) - digits.count) + digits
    }

    private func coefficients(_ first: [UInt16]) -> [UInt16] {
        let runs: [UInt16] = (0..<16).flatMap { run in (1...10).map { run << 4 | $0 } }
        return first + Set(runs + [0x00, 0xF0]).subtracting(first).sorted()
    }
}
