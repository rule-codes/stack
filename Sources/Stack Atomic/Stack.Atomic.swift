#if Atomic
    public import CPU
    public import Synchronization

    @_documentation(visibility: public)
    public struct __StackAtomic<Element: __StackAtomicLinkProtocol>: ~Copyable {

        @usableFromInline
        internal let _word: CPU.Cache.Padded<Synchronization::Atomic<UInt>>

        @inlinable
        public init() {
            self._word = CPU.Cache.Padded(Synchronization::Atomic<UInt>(0))
        }
    }

    extension __StackAtomic: Sendable where Element: Sendable {}

    extension __StackAtomic {

        @inlinable
        internal static var _parked: UInt { 1 }

        @inlinable
        internal static var _closed: UInt { 2 }

        @inlinable
        public func push(_ element: Element) -> Push {
            let word = element.word.bits
            var head = _word.value.load(ordering: .relaxed)
            var pushed = false
            while !pushed, head != Self._closed {
                element.link = head == Self._parked ? 0 : head
                (pushed, head) = _word.value.weakCompareExchange(
                    expected: head,
                    desired: word,
                    successOrdering: .releasing,
                    failureOrdering: .relaxed
                )
            }
            guard pushed else { return .closed }
            return head == Self._parked ? .wake : .added
        }

        @inlinable
        public func take() -> Chain {
            var head = _word.value.load(ordering: .relaxed)
            var taken = false
            while !taken, head > Self._closed {
                (taken, head) = _word.value.weakCompareExchange(
                    expected: head,
                    desired: 0,
                    successOrdering: .acquiring,
                    failureOrdering: .relaxed
                )
            }
            return Chain(_latest: taken ? head : 0)
        }

        @inlinable
        public func park() -> Bool {
            let (exchanged, original) = _word.value.compareExchange(
                expected: 0,
                desired: Self._parked,
                successOrdering: .acquiringAndReleasing,
                failureOrdering: .relaxed
            )
            return exchanged || original == Self._parked
        }

        @inlinable
        public func close() -> Bool {
            var head = _word.value.load(ordering: .relaxed)
            while head < Self._closed {
                head =
                    _word.value.compareExchange(
                        expected: head,
                        desired: Self._closed,
                        successOrdering: .acquiringAndReleasing,
                        failureOrdering: .relaxed
                    ).original
            }
            return head == Self._closed
        }
    }
#endif
