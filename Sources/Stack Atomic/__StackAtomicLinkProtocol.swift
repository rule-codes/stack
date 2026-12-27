#if Atomic
    @_documentation(visibility: public)
    public protocol __StackAtomicLinkProtocol {

        init(word: __StackAtomic<Self>.Word)

        var word: __StackAtomic<Self>.Word { get }

        var link: UInt { get nonmutating set }
    }
#endif
