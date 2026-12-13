public import Buffer
public import Buffer_Linear
public import Cardinal
public import Tagged

@_documentation(visibility: internal)
public protocol __StackColumnProtocol: Store.`Protocol`, ~Copyable {

    var count: Tagged<Element, Cardinal> { get }

    var isEmpty: Bool { get }
}

extension Buffer.Linear: __StackColumnProtocol
where S: Store.`Protocol`, S: ~Copyable {}

extension Buffer.Linear.Bounded: __StackColumnProtocol
where S: Store.`Protocol`, S: ~Copyable {}
