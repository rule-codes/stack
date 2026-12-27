#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark

    import Stack_Atomic
    import Testing

    private struct Link: __StackAtomicLinkProtocol, Swift.Sendable {
        let word: Stack_Atomic::__StackAtomic<Link>.Word
    }

    extension Link {
        var link: Swift.UInt {
            get {
                guard let cell = unsafe UnsafeMutablePointer<Swift.UInt>(bitPattern: word.bits) else { return 0 }
                return unsafe cell.pointee
            }
            nonmutating set {
                guard let cell = unsafe UnsafeMutablePointer<Swift.UInt>(bitPattern: word.bits) else { return }
                unsafe cell.pointee = newValue
            }
        }
    }

    private final class Held: Swift.Sendable {
        let stack = Stack_Atomic::__StackAtomic<Link>()
        let first = Held.link()
        let second = Held.link()

        deinit {
            unsafe UnsafeMutablePointer<Swift.UInt>(bitPattern: first.word.bits)?.deallocate()
            unsafe UnsafeMutablePointer<Swift.UInt>(bitPattern: second.word.bits)?.deallocate()
        }
    }

    extension Held {
        private static func link() -> Link {
            let cell = UnsafeMutablePointer<Swift.UInt>.allocate(capacity: 1)
            unsafe cell.initialize(to: 0)
            guard let word = Stack_Atomic::__StackAtomic<Link>.Word(Swift.UInt(bitPattern: cell)) else {
                preconditionFailure("a cell is aligned to eight bytes")
            }
            return Link(word: word)
        }
    }

    extension Allocations {
        // CEILING: the stack's one word lives on its own cache line, in its own allocation.
        @Test
        func `__StackAtomic.init() by hand`() {
            Self.record("__StackAtomic.init()", expected: 1) {
                let stack = Stack_Atomic::__StackAtomic<Link>()
                Benchmark.consume(stack.park())
            }
        }

        @Test
        func `__StackAtomic.Word.init(_:) by hand`() {
            Self.record("__StackAtomic.Word.init(_:)", expected: 0) {
                Benchmark.consume(Stack_Atomic::__StackAtomic<Link>.Word(8)?.bits)
            }
        }

        @Test
        func `__StackAtomic.push(_:) and take() by hand`() {
            let held = Held()
            let first = held.first
            let second = held.second
            Self.record("__StackAtomic.push(_:)", expected: 0) {
                Benchmark.consume(held.stack.push(first))
                Benchmark.consume(held.stack.push(second))
                var chain = held.stack.take()
                while let link = chain.next() { Benchmark.consume(link.word.bits) }
            }
        }

        @Test
        func `__StackAtomic.take() by hand`() {
            let held = Held()
            let first = held.first
            Self.record("__StackAtomic.take()", expected: 0) {
                Benchmark.consume(held.stack.push(first))
                var chain = held.stack.take()
                Benchmark.consume(chain.isEmpty)
                Benchmark.consume(chain.next()?.word.bits)
            }
        }

        @Test
        func `__StackAtomic.park() by hand`() {
            let held = Held()
            let first = held.first
            Self.record("__StackAtomic.park()", expected: 0) {
                Benchmark.consume(held.stack.park())
                Benchmark.consume(held.stack.push(first))
                Benchmark.consume(held.stack.take().isEmpty)
            }
        }

        @Test
        func `__StackAtomic.close() by hand`() {
            let held = Held()
            Self.record("__StackAtomic.close()", expected: 0) {
                Benchmark.consume(held.stack.close())
            }
        }

        @Test
        func `__StackAtomic.Chain.isEmpty by hand`() {
            let held = Held()
            let first = held.first
            Self.record("__StackAtomic.Chain.isEmpty", expected: 0) {
                Benchmark.consume(held.stack.push(first))
                var chain = held.stack.take()
                Benchmark.consume(chain.isEmpty)
                while let link = chain.next() { Benchmark.consume(link.word.bits) }
            }
        }

        @Test
        func `__StackAtomic.Chain.next() by hand`() {
            let held = Held()
            let first = held.first
            Self.record("__StackAtomic.Chain.next()", expected: 0) {
                Benchmark.consume(held.stack.push(first))
                var chain = held.stack.take()
                Benchmark.consume(chain.next()?.word.bits)
            }
        }
    }
#endif
