public protocol SchemaDerivable {
    static func schema() -> Schema
}

public protocol SchemaObjectDerivable {
    static func objectSchema() -> Schema.Field
}
