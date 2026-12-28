import Random
import Stack
import Testing

extension `Stack Tests`.Integration {
    @Test
    func `600 mixed ops: duplicates, interleaved push/pop, growth across reallocations`() {
        var rng = Random.Splitmix64(seed: 0x5EED_1234_ABCD_0001)
        var stack = Stack<Int>()
        var oracle: [Int] = []

        let totalOps = 600
        var pushes = 0
        var interleavedPops = 0

        for _ in 0..<totalOps {

            let doPush = oracle.isEmpty || (Int(rng.next() % 100) < 58)
            if doPush {
                let value = Int(rng.next() % 40)
                stack.push(value)
                oracle.append(value)
                pushes += 1
            } else {
                let expected = oracle.removeLast()
                let got = stack.pop()
                #expect(got == expected)
                interleavedPops += 1
            }
        }

        var tail: [Int] = []
        while let next = stack.pop() { tail.append(next) }
        var oracleTail: [Int] = []
        while let next = oracle.popLast() { oracleTail.append(next) }
        #expect(tail == oracleTail)

        let overDrain = stack.pop()
        #expect(overDrain == nil)

        #expect(pushes + interleavedPops == totalOps)
        #expect(pushes >= 300)
        #expect(interleavedPops >= 100)
    }
}
