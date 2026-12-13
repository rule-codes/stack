#if Atomic
    public import Stack

    extension __Stack where S: ~Copyable, S: __StackColumnProtocol, S.Element: __StackAtomicLinkProtocol {

        public typealias Atomic = __StackAtomic<S.Element>
    }
#endif
