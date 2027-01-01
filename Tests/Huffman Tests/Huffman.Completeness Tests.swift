import Huffman
import Testing

@Suite struct `Huffman.Completeness Tests` {
    @Test func `a set of lengths is complete, incomplete or oversubscribed`() throws {
        #expect(try Huffman.Lengths([1, 2, 2]).completeness == .complete)
        #expect(try Huffman.Lengths([1, 2, 0]).completeness == .incomplete)
        #expect(try Huffman.Lengths([1, 1, 2]).completeness == .oversubscribed)
        #expect(try Huffman.Lengths([]).completeness == .incomplete)
    }

    @Test func `one word of 32 bits more or less is seen`() throws {
        let complete = (1...32).map { Huffman.Length(clamping: $0) } + [32]
        #expect(try Huffman.Lengths(complete).completeness == .complete)
        #expect(try Huffman.Lengths(complete.dropLast()).completeness == .incomplete)
        #expect(try Huffman.Lengths(complete + [32]).completeness == .oversubscribed)
    }

    @Test func `the fixed codes of RFC 1951 are complete and, for 30 distances, incomplete`() throws {
        let literals =
            [Huffman.Length](repeating: 8, count: 144) + [Huffman.Length](repeating: 9, count: 112)
            + [Huffman.Length](repeating: 7, count: 24) + [Huffman.Length](repeating: 8, count: 8)
        #expect(try Huffman.Code(Huffman.Lengths(literals)).completeness == .complete)
        let distances = try Huffman.Lengths(repeatElement(5, count: 30))
        #expect(try Huffman.Code(distances).completeness == .incomplete)
    }
}
