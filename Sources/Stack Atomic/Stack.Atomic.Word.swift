#if Atomic
    extension __StackAtomic {

        @frozen
        public struct Word: Equatable {

            public let bits: UInt

            @inlinable
            public init?(_ bits: UInt) {
                guard bits != 0, bits & 3 == 0 else { return nil }
                self.bits = bits
            }

            @inlinable
            internal init(_linked bits: UInt) {
                self.bits = bits
            }
        }
    }

    extension __StackAtomic.Word: Swift.Hashable where Element: Swift.Hashable {}
#endif
