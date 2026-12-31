#if Atomic
    extension __StackAtomic {

        public struct Chain: ~Copyable {

            @usableFromInline
            internal var _first: UInt

            @inlinable
            internal init(_latest word: UInt) {
                var earlier: UInt = 0
                var current = word
                while current != 0 {
                    let element = Element(word: __StackAtomic.Word(_linked: current))
                    let later = element.link
                    element.link = earlier
                    earlier = current
                    current = later
                }
                self._first = earlier
            }
        }
    }

    extension __StackAtomic.Chain: Sendable where Element: Sendable {}

    extension __StackAtomic.Chain {

        @inlinable
        public var isEmpty: Bool { _first == 0 }

        @inlinable
        public mutating func next() -> Element? {
            if _first == 0 { return nil }
            let element = Element(word: __StackAtomic.Word(_linked: _first))
            _first = element.link
            return element
        }
    }

    extension __StackAtomic.Chain: Swift.Equatable where Element: Swift.Equatable {}
    extension __StackAtomic.Chain: Swift.Hashable where Element: Swift.Hashable {}
#endif
