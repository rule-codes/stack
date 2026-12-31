#if Atomic
    extension __StackAtomic {

        @frozen
        public enum Push: Equatable {

            case added

            case wake

            case closed
        }
    }
#endif
