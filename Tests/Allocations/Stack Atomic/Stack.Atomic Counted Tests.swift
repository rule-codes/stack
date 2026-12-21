#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark

    import Stack_Atomic
    import Testing

    private struct Link: __StackAtomicLinkProtocol {
        let word: Swift.UInt
    }

    extension Link {
        // SAFETY: the counted suite is serialized; the two cells are allocated once and never freed.
        nonisolated(unsafe) static let cells: UnsafeMutablePointer<Swift.UInt> = {
            let cells = UnsafeMutablePointer<Swift.UInt>.allocate(capacity: 2)
            unsafe cells.initialize(repeating: 0, count: 2)
            return unsafe cells
        }()

        static var first: Link { Link(word: Swift.UInt(bitPattern: unsafe cells)) }

        static var second: Link { Link(word: Swift.UInt(bitPattern: unsafe cells + 1)) }

        var link: Swift.UInt {
            get {
                guard let cell = unsafe UnsafeMutablePointer<Swift.UInt>(bitPattern: word) else { return 0 }
                return unsafe cell.pointee
            }
            nonmutating set {
                guard let cell = unsafe UnsafeMutablePointer<Swift.UInt>(bitPattern: word) else { return }
                unsafe cell.pointee = newValue
            }
        }
    }

    private final class Held: Swift.Sendable {
        let stack = Stack_Atomic::__StackAtomic<Link>()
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
        func `__StackAtomic.push(_:) and take() by hand`() {
            let held = Held()
            let first = Link.first
            let second = Link.second
            Self.record("__StackAtomic.push(_:)", expected: 0) {
                Benchmark.consume(held.stack.push(first))
                Benchmark.consume(held.stack.push(second))
                var chain = held.stack.take()
                while let link = chain.next() { Benchmark.consume(link.word) }
            }
        }

        @Test
        func `__StackAtomic.take() by hand`() {
            let held = Held()
            let first = Link.first
            Self.record("__StackAtomic.take()", expected: 0) {
                Benchmark.consume(held.stack.push(first))
                var chain = held.stack.take()
                Benchmark.consume(chain.isEmpty)
                Benchmark.consume(chain.next()?.word)
            }
        }

        @Test
        func `__StackAtomic.park() by hand`() {
            let held = Held()
            let first = Link.first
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
            let first = Link.first
            Self.record("__StackAtomic.Chain.isEmpty", expected: 0) {
                Benchmark.consume(held.stack.push(first))
                var chain = held.stack.take()
                Benchmark.consume(chain.isEmpty)
                while let link = chain.next() { Benchmark.consume(link.word) }
            }
        }

        @Test
        func `__StackAtomic.Chain.next() by hand`() {
            let held = Held()
            let first = Link.first
            Self.record("__StackAtomic.Chain.next()", expected: 0) {
                Benchmark.consume(held.stack.push(first))
                var chain = held.stack.take()
                Benchmark.consume(chain.next()?.word)
            }
        }
    }
#endif
