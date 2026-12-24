# stack

Use this package when your task needs last-in-first-out storage, including for ~Copyable elements: push, read the top, pop.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/stack", branch: "main")`
- `.product(name: "Stack", package: "stack")`
- `.product(name: "Stack Atomic", package: "stack")`, which needs `traits: ["Atomic"]` on the `.package` line
- `.product(name: "Stack Test Support", package: "stack")`

## Products

- `Stack` (library)
- `Stack Atomic` (library)
- `Stack Test Support` (library)

## Traits

- `Atomic`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Stack

- `Stack` (typealias)
- `__Stack` (struct)
- `__Stack.Bounded` (typealias)
- `__Stack.Error` (enum)

### Stack_Atomic

- `__Stack.Atomic` (typealias)
- `__StackAtomic` (struct)
- `__StackAtomic.Chain` (struct)
- `__StackAtomic.Push` (enum)
- `__StackAtomicLinkProtocol` (protocol)

### Stack_Test_Support

- `__StackAtomic.Laws` (enum)

## Laws

- `__StackAtomic.Laws.link(_:)`
