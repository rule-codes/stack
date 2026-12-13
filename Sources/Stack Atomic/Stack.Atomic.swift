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
            let word = element.word
            precondition(word > Self._closed && word & 3 == 0, "an element's word is a multiple of four, and not zero")
            var head = _word.value.load(ordering: .relaxed)
            while head != Self._closed {
                element.link = head == Self._parked ? 0 : head
                let (exchanged, original) = _word.value.weakCompareExchange(
                    expected: head,
                    desired: word,
                    successOrdering: .releasing,
                    failureOrdering: .relaxed
                )
                if exchanged { return head == Self._parked ? .wake : .added }
                head = original
            }
            return .closed
        }

        @inlinable
        public func take() -> Chain {
            var head = _word.value.load(ordering: .relaxed)
            while head > Self._closed {
                let (exchanged, original) = _word.value.weakCompareExchange(
                    expected: head,
                    desired: 0,
                    successOrdering: .acquiring,
                    failureOrdering: .relaxed
                )
                if exchanged { return Chain(_latest: head) }
                head = original
            }
            return Chain(_latest: 0)
        }

        @inlinable
        public func park() -> Bool {
            var head = _word.value.load(ordering: .relaxed)
            while head == 0 {
                let (exchanged, original) = _word.value.weakCompareExchange(
                    expected: 0,
                    desired: Self._parked,
                    successOrdering: .acquiringAndReleasing,
                    failureOrdering: .relaxed
                )
                if exchanged { return true }
                head = original
            }
            return head == Self._parked
        }

        @inlinable
        public func close() -> Bool {
            var head = _word.value.load(ordering: .relaxed)
            while head < Self._closed {
                let (exchanged, original) = _word.value.weakCompareExchange(
                    expected: head,
                    desired: Self._closed,
                    successOrdering: .acquiringAndReleasing,
                    failureOrdering: .relaxed
                )
                if exchanged { return true }
                head = original
            }
            return head == Self._closed
        }
    }
#endif
