#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bit_Pattern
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

        @Test
        func `Huffman.Code.init(_:)`() throws {
            let lengths = try Huffman.Lengths([3, 3, 3, 3, 3, 2, 4, 4])
            Self.record("Huffman.Code.init(_:)", expected: 3) {
                do throws(Huffman.Error) {
                    Benchmark.consume(try Huffman.Code(lengths))
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `Huffman.Table.init(_:order:)`() throws {
            let code = try Huffman.Code(Huffman.Lengths([3, 3, 3, 3, 3, 2, 4, 4]))
            Self.record("Huffman.Table.init(_:order:)", expected: 1) {
                Benchmark.consume(Huffman.Table(code, order: .msb))
            }
        }

        @Test
        func `Huffman.Table.subscript(_:)`() throws {
            let code = try Huffman.Code(Huffman.Lengths([3, 3, 3, 3, 3, 2, 4, 4]))
            let table = Huffman.Table(code, order: .msb)
            Self.record("Huffman.Table.subscript(_:)", expected: 0) {
                Benchmark.consume(table[0b1110 << 28])
            }
        }

        @Test
        func `Huffman.Code.subscript(_:)`() throws {
            let code = try Huffman.Code(Huffman.Lengths([3, 3, 3, 3, 3, 2, 4, 4]))
            Self.record("Huffman.Code.subscript(_:)", expected: 0) {
                Benchmark.consume(code[6])
            }
        }

        @Test
        func `Huffman.Code.completeness`() throws {
            let code = try Huffman.Code(Huffman.Lengths([3, 3, 3, 3, 3, 2, 4, 4]))
            Self.record("Huffman.Code.completeness", expected: 0) {
                Benchmark.consume(code.completeness)
            }
        }

        @Test
        func `Huffman.Lengths.completeness`() throws {
            let lengths = try Huffman.Lengths([3, 3, 3, 3, 3, 2, 4, 4])
            Self.record("Huffman.Lengths.completeness", expected: 1) {
                Benchmark.consume(lengths.completeness)
            }
        }
    }
#endif
