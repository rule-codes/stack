# stack

Use this package when your task needs last-in-first-out storage, including for `~Copyable` elements: push, read the top, pop. Start from `Stack<E>`, which grows without limit, or `Stack<E>.Bounded` when the number of elements must never exceed a capacity fixed at creation. If you need indexed access, use array; if you need first-in-first-out order, use Queue Linked. Use `Stack<E>.Atomic` (product Stack Atomic, trait `Atomic`) when several threads push and a consumer takes everything at once, without a lock and without an allocation: `E` is a handle that conforms to `__StackAtomicLinkProtocol`, and gives one word of its own for the link.

## Laws

- `pop()` returns elements in the reverse of the order they were pushed, across any interleaving of pushes and pops and across growth of the storage. On an empty stack it returns `nil` and leaves the stack empty.
- `top` is the most recently pushed element that has not been popped. Reading it on an empty stack is a programming error and traps, because the slot `count - 1` is converted to `UInt`.
- `Stack<E>.push` never fails.
- `Stack<E>.Bounded` holds exactly the `capacity` it was created with, no more. A push onto a full stack throws `.full`, leaves count and top unchanged, and destroys the rejected element.
- `take()` consumes the stack and returns its storage with every element in place; `init(column:)` on that storage gives back a stack with the same contents and order.
- `Stack<E>.Atomic` is one word on its own cache line. The word is empty, a chain of elements, parked or closed. `init()` makes the one allocation; `push`, `take`, `park` and `close` allocate nothing.
- An element's `word` is not zero and is a multiple of four, `E(word:)` of that word is the same element, and its `link` holds what was written to it. The stack owns the `link` from the push until the chain gives the element back.
- `push` is safe from any thread. It answers `added`, or `wake` when the stack was parked, or `closed`: then the stack did not take the element.
- `take` is safe from any thread. It empties the stack and gives a chain of every element pushed before it, earliest first; each pushed element is given once. On an empty, parked or closed stack the chain is empty and the stack stays as it was.
- `park` answers `true` when the stack is parked after it, which it is only from empty; exactly one push answers `wake` for each park. `park` and `wake` are for one consumer.
- `close` answers `true` when the stack is closed after it, which it is only from empty or parked. With an element waiting, `park` and `close` answer `false` and change nothing. No push succeeds after a close.
