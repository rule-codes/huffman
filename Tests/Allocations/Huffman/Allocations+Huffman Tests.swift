#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Huffman
    import Testing

    extension Allocations {
        @Test
        func `Huffman.Code.init(counts:symbols:)`() {
            Self.record("Huffman.Code.init(counts:symbols:)", expected: 1) {
                do throws(Huffman.Error) {
                    Benchmark.consume(try Huffman.Code(counts: [0, 3, 2], symbols: [0, 1, 2, 3, 4]))
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `Huffman.Lengths.init(frequencies:limit:ones:)`() {
            Self.record("Huffman.Lengths.init(frequencies:limit:ones:)", expected: 19) {
                do throws(Huffman.Error) {
                    Benchmark.consume(try Huffman.Lengths(frequencies: [1, 1, 2, 3, 5], limit: 15, ones: .available))
                } catch {
                    Issue.record(error)
                }
            }
        }
    }
#endif
