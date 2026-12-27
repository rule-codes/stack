#if Atomic
    import Foundation
    import Stack
    import Stack_Atomic
    import Stack_Test_Support
    import Synchronization
    import Testing

    private struct Cell {
        var link: UInt
        var producer: Int
        var sequence: Int
    }

    private struct Node: __StackAtomicLinkProtocol, Sendable {
        let word: __StackAtomic<Node>.Word
    }

    extension Node {
        private var cell: UnsafeMutablePointer<Cell> {
            guard let cell = unsafe UnsafeMutablePointer<Cell>(bitPattern: word.bits) else {
                preconditionFailure("a node's word is the address of its cell")
            }
            return unsafe cell
        }

        var link: UInt {
            get { unsafe cell.pointee.link }
            nonmutating set { unsafe cell.pointee.link = newValue }
        }

        var producer: Int { unsafe cell.pointee.producer }

        var sequence: Int { unsafe cell.pointee.sequence }
    }

    private final class Cells: Sendable {
        let base: UInt
        let count: Int

        init(producer: Int, count: Int) {
            let cells = UnsafeMutablePointer<Cell>.allocate(capacity: count)
            for sequence in 0..<count {
                unsafe (cells + sequence).initialize(to: Cell(link: 0, producer: producer, sequence: sequence))
            }
            self.base = UInt(bitPattern: cells)
            self.count = count
        }

        deinit {
            unsafe UnsafeMutablePointer<Cell>(bitPattern: base)?.deallocate()
        }
    }

    extension Cells {
        subscript(sequence: Int) -> Node {
            guard let word = Stack<Node>.Atomic.Word(base + UInt(sequence * MemoryLayout<Cell>.stride)) else {
                preconditionFailure("a cell is aligned to eight bytes")
            }
            return Node(word: word)
        }
    }

    private final class Shared: Sendable {
        let stack = Stack<Node>.Atomic()
        let wakes = Atomic<Int>(0)
        let accepted = Atomic<Int>(0)
        let refused = Atomic<Int>(0)
        let finished = Atomic<Int>(0)
    }

    extension Shared {
        func push(_ node: Node) -> Stack<Node>.Atomic.Push { stack.push(node) }

        func park() -> Bool { stack.park() }

        func close() -> Bool { stack.close() }

        func take() -> [Node] {
            var chain = stack.take()
            var nodes: [Node] = []
            while let node = chain.next() { nodes.append(node) }
            return nodes
        }

        func produce(threads: Int, pushes: Int, _ push: @escaping @Sendable (Shared, Node) -> Bool) -> [Cells] {
            let cells = (0..<threads).map { Cells(producer: $0, count: pushes) }
            for own in cells {
                Thread.detachNewThread {
                    var sequence = 0
                    while sequence < pushes, push(self, own[sequence]) { sequence += 1 }
                    self.finished.add(1, ordering: .releasing)
                }
            }
            return cells
        }

        func join(_ cells: consuming [Cells]) {
            while finished.load(ordering: .acquiring) < cells.count {}
        }
    }

    @Suite
    struct `Stack.Atomic Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }

    extension `Stack.Atomic Tests`.Unit {
        @Test
        func `a node keeps the laws of a link`() {
            let cells = Cells(producer: 0, count: 2)
            #expect(Stack<Node>.Atomic.Laws.link(cells[0]))
            #expect(Stack<Node>.Atomic.Laws.link(cells[1]))
        }

        @Test
        func `take gives the elements in arrival order and leaves the stack empty`() {
            let cells = Cells(producer: 0, count: 3)
            let stack = Shared()
            #expect(stack.push(cells[0]) == .added)
            #expect(stack.push(cells[1]) == .added)
            #expect(stack.push(cells[2]) == .added)
            #expect(stack.take().map(\.sequence) == [0, 1, 2])
            #expect(stack.take().isEmpty)
        }

        @Test
        func `a chain is empty once its last element is given`() {
            let cells = Cells(producer: 0, count: 1)
            let stack = Stack<Node>.Atomic()
            let answer = stack.push(cells[0])
            #expect(answer == .added)
            var chain = stack.take()
            let before = chain.isEmpty
            let sequence = chain.next()?.sequence
            let after = chain.isEmpty
            let end = chain.next()?.sequence
            #expect(!before)
            #expect(sequence == 0)
            #expect(after)
            #expect(end == nil)
        }

        @Test
        func `an element given by a chain is pushed again while the chain still holds others`() {
            let cells = Cells(producer: 0, count: 2)
            let stack = Stack<Node>.Atomic()
            _ = stack.push(cells[0])
            _ = stack.push(cells[1])
            var chain = stack.take()
            let first = chain.next()?.sequence
            let again = stack.push(cells[0])
            let second = chain.next()?.sequence
            let end = chain.next()?.sequence
            var later = stack.take()
            let pushed = later.next()?.sequence
            #expect(first == 0)
            #expect(again == .added)
            #expect(second == 1)
            #expect(end == nil)
            #expect(pushed == 0)
        }

        @Test
        func `the push onto a parked stack answers wake, and the next one added`() {
            let cells = Cells(producer: 0, count: 2)
            let stack = Shared()
            #expect(stack.park())
            #expect(stack.push(cells[0]) == .wake)
            #expect(stack.push(cells[1]) == .added)
            #expect(stack.take().map(\.sequence) == [0, 1])
        }

        @Test
        func `a closed stack answers closed and takes nothing`() {
            let cells = Cells(producer: 0, count: 1)
            let stack = Shared()
            #expect(stack.close())
            #expect(stack.push(cells[0]) == .closed)
            #expect(stack.take().isEmpty)
            #expect(stack.push(cells[0]) == .closed)
        }
    }

    extension `Stack.Atomic Tests`.`Edge Case` {
        @Test
        func `a word is no zero and leaves its low two bits free`() {
            #expect((0...8).filter { Stack<Node>.Atomic.Word($0) != nil } == [4, 8])
            #expect(Stack<Node>.Atomic.Word(UInt.max) == nil)
            #expect(Stack<Node>.Atomic.Word(UInt.max - 3)?.bits == UInt.max - 3)
        }

        @Test
        func `park and close fail while an element waits, and succeed after the take`() {
            let cells = Cells(producer: 0, count: 1)
            let stack = Shared()
            #expect(stack.push(cells[0]) == .added)
            #expect(!stack.park())
            #expect(!stack.close())
            #expect(stack.take().map(\.sequence) == [0])
            #expect(stack.park())
            #expect(stack.close())
        }

        @Test
        func `a parked stack stays parked through a take and a second park`() {
            let cells = Cells(producer: 0, count: 1)
            let stack = Shared()
            #expect(stack.park())
            #expect(stack.take().isEmpty)
            #expect(stack.park())
            #expect(stack.push(cells[0]) == .wake)
        }

        @Test
        func `a closed stack stays closed through park, take and close`() {
            let cells = Cells(producer: 0, count: 1)
            let stack = Shared()
            #expect(stack.park())
            #expect(stack.close())
            #expect(!stack.park())
            #expect(stack.take().isEmpty)
            #expect(stack.close())
            #expect(stack.push(cells[0]) == .closed)
        }
    }

    extension `Stack.Atomic Tests`.Integration {
        static let producers = 4
        static let pushes = 50_000

        @Test
        func `every element pushed by several threads is taken once, in each producer's order`() {
            let shared = Shared()
            let cells = shared.produce(threads: Self.producers, pushes: Self.pushes) { shared, node in
                if shared.push(node) == .closed { shared.refused.add(1, ordering: .relaxed) }
                return true
            }
            var next = [Int](repeating: 0, count: Self.producers)
            var taken = 0
            while taken < Self.producers * Self.pushes {
                let nodes = shared.take()
                for node in nodes {
                    #expect(node.sequence == next[node.producer])
                    next[node.producer] = node.sequence + 1
                }
                taken += nodes.count
            }
            shared.join(cells)
            #expect(next == [Int](repeating: Self.pushes, count: Self.producers))
            #expect(shared.refused.load(ordering: .relaxed) == 0)
            #expect(shared.take().isEmpty)
        }

        @Test
        func `each park is answered by one wake`() {
            let shared = Shared()
            #expect(shared.park())
            var parks = 1
            let cells = shared.produce(threads: Self.producers, pushes: Self.pushes) { shared, node in
                if shared.push(node) == .wake { shared.wakes.add(1, ordering: .relaxed) }
                return true
            }
            var taken = 0
            while taken < Self.producers * Self.pushes {
                var nodes = shared.take()
                while nodes.isEmpty { nodes = shared.take() }
                taken += nodes.count
                if taken < Self.producers * Self.pushes, shared.park() { parks += 1 }
            }
            shared.join(cells)
            #expect(shared.wakes.load(ordering: .relaxed) == parks)
        }

        @Test
        func `no push succeeds after a close, and every push before it is taken`() {
            let shared = Shared()
            let cells = shared.produce(threads: Self.producers, pushes: Self.pushes) { shared, node in
                if shared.push(node) != .closed {
                    shared.accepted.add(1, ordering: .relaxed)
                    return true
                }
                if shared.push(node) != .closed { shared.refused.add(1, ordering: .relaxed) }
                return false
            }
            var taken = 0
            var closed = false
            while !closed {
                taken += shared.take().count
                if taken >= Self.pushes { closed = shared.close() }
            }
            shared.join(cells)
            #expect(shared.accepted.load(ordering: .relaxed) == taken)
            #expect(shared.refused.load(ordering: .relaxed) == 0)
            #expect(shared.take().isEmpty)
        }
    }
#endif
