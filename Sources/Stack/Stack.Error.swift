extension __Stack where S: ~Copyable {

    public enum Error: Swift::Error, Equatable {

        case full
    }
}
