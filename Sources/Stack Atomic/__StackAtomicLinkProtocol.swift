#if Atomic
    @_documentation(visibility: public)
    public protocol __StackAtomicLinkProtocol {

        init(word: UInt)

        var word: UInt { get }

        var link: UInt { get nonmutating set }
    }
#endif
