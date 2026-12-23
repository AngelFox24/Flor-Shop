protocol Listable: Hashable, Equatable {
    var identifier: String { get }
    var name: String { get }
}
