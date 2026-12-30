import Cardinal
import Stack
import Storage
import Tagged
import Testing

@Suite
struct `Stack Capacity Tests` {
    @Test
    func `both inits refuse a capacity whose bytes do not fit`() {
        #expect(throws: (any Swift.Error).self) { _ = try Stack<Int>(minimumCapacity: .init(Tagged<Int, Cardinal>(UInt.max))).count }
        #expect(throws: (any Swift.Error).self) { _ = try Stack<Int>.Bounded(capacity: .init(Tagged<Int, Cardinal>(UInt.max))).count }
    }
}
