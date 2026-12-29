public import Buffer
public import Buffer_Linear
public import Cardinal
public import Index
public import Memory
public import Ordinal
public import Storage
public import Tagged

@_documentation(visibility: public)
@frozen
public struct __Stack<S: ~Copyable>: ~Copyable {

    @usableFromInline
    package var column: S

    @inlinable
    public init(column: consuming S) { self.column = column }
}

extension __Stack where S: ~Copyable {

    @inlinable
    public consuming func take() -> S { column }
}

extension __Stack: Copyable where S: Copyable {}
extension __Stack: Sendable where S: Sendable & ~Copyable {}

extension __Stack where S: ~Copyable, S: __StackColumnProtocol {

    @inlinable
    public var count: Tagged<S.Element, Cardinal> { column.count }

    @inlinable
    public var isEmpty: Bool { column.isEmpty }

    @inlinable
    package var last: Index<S.Element> {
        count.subtract.saturating(.one).map(Ordinal.init)
    }

    @inlinable
    public func peek<R: ~Copyable>(_ body: (borrowing S.Element) -> R) -> R? {
        guard !isEmpty else { return nil }
        return body(column[last])
    }

    @inlinable
    public mutating func pop() -> S.Element? {
        guard !isEmpty else { return nil }
        return column.move(at: last)
    }
}

extension __Stack where S: ~Copyable, S: __StackColumnProtocol, S.Element: Copyable {

    @inlinable
    public var top: S.Element? { peek { $0 } }
}

extension __Stack where S: ~Copyable {

    @inlinable
    public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity
    ) where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear {
        self.init(column: S(minimumCapacity: minimumCapacity))
    }

    @inlinable
    public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>()
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear {
        self.init(minimumCapacity: .init(clamping: Tagged<E, Cardinal>(4 as UInt)))
    }

    @inlinable
    public mutating func push<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        _ element: consuming E
    ) where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear {
        column.append(element)
    }
}
