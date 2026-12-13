#if Atomic
    extension __StackAtomic {

        @frozen
        public enum Push: Sendable, Equatable {

            case added

            case wake

            case closed
        }
    }
#endif
