import Huffman
import Testing

@Suite struct `Huffman.Length Tests` {
    @Test func `a length holds 0 to 32 bits, and a greater one is refused`() throws {
        for bits in 0...32 as ClosedRange<UInt8> { #expect(try Huffman.Length(bits: bits).bits == bits) }
        for bits in 33...UInt8.max {
            #expect(throws: Huffman.Error.length(bits)) { try Huffman.Length(bits: bits) }
        }
        #expect(Huffman.Length.longest == 32)
    }

    @Test(arguments: [(-1, 0), (0, 0), (7, 7), (32, 32), (33, 32), (300, 32)] as [(Int, Huffman.Length)])
    func `clamping takes the nearest length there is`(bits: Int, length: Huffman.Length) {
        #expect(Huffman.Length(clamping: bits) == length)
    }

    @Test func `lengths are ordered by their bits`() {
        #expect([3, 1, 2].sorted() == [1, 2, 3] as [Huffman.Length])
        #expect(!((2 as Huffman.Length) < 2))
    }
}
