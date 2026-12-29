#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Stack
    import Tagged
    import Testing

    extension Allocations {
        static let capacity = Tagged<Swift.Int, Cardinal>(8 as Swift.UInt)
        static let element: Swift.Int = 7

        static func filled() -> Stack::Stack<Swift.Int> {
            var stack = Stack::Stack<Swift.Int>(minimumCapacity: .init(clamping: Self.capacity))
            stack.push(1)
            stack.push(2)
            stack.push(3)
            return stack
        }

        @Test
        func `__Stack.init() by hand`() {
            Self.record("__Stack.init()", expected: 1) {
                Benchmark.consume(Stack::Stack<Swift.Int>())
            }
        }

        @Test
        func `__Stack.init(minimumCapacity:) by hand`() {
            Self.record("__Stack.init(minimumCapacity:)", expected: 1) {
                Benchmark.consume(Stack::Stack<Swift.Int>(minimumCapacity: .init(clamping: Self.capacity)))
            }
        }

        @Test
        func `__Stack.init(capacity:) by hand`() {
            Self.record("__Stack.init(capacity:)", expected: 1) {
                Benchmark.consume(Stack::Stack<Swift.Int>.Bounded(capacity: .init(clamping: Self.capacity)))
            }
        }

        @Test
        func `__Stack.push(_:) by hand`() {
            var stack = Stack::Stack<Swift.Int>(minimumCapacity: .init(clamping: Self.capacity))
            Self.record("__Stack.push(_: E) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear", expected: 0) {
                stack.push(Self.element)
            }
            Benchmark.consume(stack.count)
        }

        @Test
        func `__Stack.push(_:) of a bounded stack by hand`() {
            var stack = Stack::Stack<Swift.Int>.Bounded(capacity: .init(clamping: Self.capacity))
            Self.record("__Stack.push(_: E) where S == Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>>.Linear.Bounded", expected: 0) {
                Benchmark.consume(Swift.Result { () throws(Stack::Stack<Swift.Int>.Bounded.Error) in try stack.push(Self.element) })
            }
            Benchmark.consume(stack.count)
        }

        @Test
        func `__Stack.pop() by hand`() {
            var stack = Self.filled()
            Self.record("__Stack.pop()", expected: 0) {
                Benchmark.consume(stack.pop())
            }
        }

        @Test
        func `__Stack.count by hand`() {
            let stack = Self.filled()
            Self.record("__Stack.count", expected: 0) {
                Benchmark.consume(stack.count)
            }
        }

        @Test
        func `__Stack.isEmpty by hand`() {
            let stack = Self.filled()
            Self.record("__Stack.isEmpty", expected: 0) {
                Benchmark.consume(stack.isEmpty)
            }
        }

        @Test
        func `__Stack.top by hand`() {
            let stack = Self.filled()
            Self.record("__Stack.top", expected: 0) {
                Benchmark.consume(stack.top)
            }
        }

        @Test
        func `__Stack.peek(_:) by hand`() {
            let stack = Self.filled()
            Self.record("__Stack.peek(_:)", expected: 0) {
                Benchmark.consume(stack.peek { $0 })
            }
        }

        @Test
        func `__Stack.take() by hand`() {
            var first: Stack::Stack<Swift.Int>? = Self.filled()
            var second: Stack::Stack<Swift.Int>? = Self.filled()
            Self.record("__Stack.take()", expected: 0) {
                if let stack = first.take() {
                    Benchmark.consume(stack.take())
                } else if let stack = second.take() {
                    Benchmark.consume(stack.take())
                }
            }
        }
    }
#endif
