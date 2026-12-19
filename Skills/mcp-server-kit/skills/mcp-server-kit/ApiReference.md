# MCPServerKit API Reference

## LocalMCPServer

```swift
public final class LocalMCPServer {
    public init(name: String, version: String, instructions: String? = nil, strictConfig: Bool = false, features: [FeatureModule])
    public func start() async throws
}
```

`start()` serves over stdio and waits for the server to finish. It shuts down gracefully on `SIGINT` or `SIGTERM` and can throw errors from startup or while the server is running.

For initial discovery, clients should request the tool, resource, and prompt lists after initialization; the server does not emit list-changed notifications on startup.

## FeatureModule

```swift
public struct FeatureModule {
    public let capabilities: [FeatureCapability]
    public init(capabilities: [FeatureCapability])
}
```

## FeatureCapability

```swift
public struct FeatureCapability {
    public let resources: [any ResourceModule]
    public let prompts: [any PromptModule]

    public init<Handler: ToolHandler>(handler: Handler, resources: [any ResourceModule] = [], prompts: [any PromptModule] = [])
}
```

## MCPToolDescriptor

Enum protocol. Each case represents a tool.

```swift
public protocol MCPToolDescriptor: CaseIterable, Sendable {
    var name: String { get }
    var description: String? { get }
    var inputSchema: Schema { get }
    var annotations: ToolAnnotations { get }
}
```

MCPServerKit builds the MCP `Tool` and resolves tool names from these cases internally; conformers implement only the four properties.

## ToolAnnotations

```swift
public struct ToolAnnotations: Sendable, Equatable {
    public let title: String?
    public let readOnlyHint: Bool?
    public let destructiveHint: Bool?
    public let idempotentHint: Bool?
    public let openWorldHint: Bool?

    public init(title: String? = nil, readOnlyHint: Bool? = nil, destructiveHint: Bool? = nil, idempotentHint: Bool? = nil, openWorldHint: Bool? = nil)
}
```

A `nil` hint is not sent, so the client assumes the MCP default: `readOnlyHint` false, `destructiveHint` true, `idempotentHint` false, `openWorldHint` true. Use `.init()` for a tool with no annotations.

## ToolHandler

```swift
public protocol ToolHandler: ToolHandlerHelpers {
    associatedtype Descriptor: MCPToolDescriptor
    func handle(_ descriptor: Descriptor, arguments: ToolArguments) async throws -> ToolResult
}
```

## ToolArguments

The arguments of a tool call. They are empty if the client sent none.

```swift
public struct ToolArguments: Sendable {
    public init()
    public init(encoding source: some Encodable) throws

    public func contains(_ key: String) -> Bool
    public func requireString(_ key: String) throws -> String
    public func optionalString(_ key: String) -> String?
    public func requireBool(_ key: String) throws -> Bool
    public func optionalInt(_ key: String) -> Int?
    public func decode<T: Decodable>(_ type: T.Type) throws -> T
}
```

The `require` methods throw `ToolArgumentError.missingOrInvalid` when the argument is absent or has the wrong type. The `optional` methods return `nil` in both cases. Use `contains` to distinguish an omitted argument from a supplied value, including explicit null. `optionalInt` accepts whole numbers sent as decimals, such as `3.0`, and returns `nil` for numbers that don't fit in `Int`.

`decode` wraps decoding failures in `ToolArgumentError.decodingError`. It uses `Decodable`; it does not validate against `inputSchema`. Enforce constraints such as numeric bounds in your argument type or domain layer.

In handler tests, build arguments with `try ToolArguments(encoding: ["name": "Ada"])` or from any `Encodable` type that encodes to a JSON object; anything else throws.

## ToolHandlerHelpers

Available on all `ToolHandler` conformers:

```swift
func encodePayload<T: Encodable>(_ payload: T, formatting: PayloadFormatting = .compact) -> String
```

`PayloadFormatting`: `.compact` or `.prettyPrinted`. Both sort JSON keys. Encoding failure returns `{"message":"Failed to encode payload"}` rather than throwing or setting a tool result's `isError` flag.

## ToolResult

```swift
public struct ToolResult: Sendable, Equatable {
    public let content: [Content]
    public let isError: Bool

    public init(content: [Content], isError: Bool = false)
    public static func text(_ text: String) -> ToolResult  // one text, isError false

    public struct Content: Sendable, Equatable {
        public var textValue: String? { get }  // nil for an embedded resource

        public static func text(_ text: String) -> Content
        public static func resource(_ content: ResourceContent) -> Content
    }
}
```

Return `.text(...)` from a handler for a single text, and use the initializer for several content items. To report a failure, throw a `ToolErrorConvertible` error instead of setting `isError` yourself, so the client receives an error code. In handler tests, check `result.content.first?.textValue`.

## Schema API

### Schema.object

`Schema` is the type of `inputSchema`. `Schema.object(_:)` returns a `Schema` built from properties with required/optional markers:

```swift
Schema.object([
    "name": .required(.string(description: "The user's name")),
    "age": .optional(.int(description: "Age in years", minimum: 0, maximum: 150)),
    "active": .required(.bool(description: "Whether active"))
])
```

### Schema.Field

```swift
public indirect enum Field {
    case object([String: RequiredSchema])
    case bool(description: String? = nil)
    case string(description: String? = nil, nullable: Bool = false)
    case int(description: String? = nil, minimum: Int? = nil, maximum: Int? = nil, nullable: Bool = false)
    case double(description: String? = nil, minimum: Double? = nil, maximum: Double? = nil, nullable: Bool = false)
    case array(of: Field, description: String? = nil)
}
```

### Schema.RequiredSchema

```swift
public enum RequiredSchema {
    case required(Field)
    case optional(Field)
}
```

### SchemaDerivable / SchemaObjectDerivable

```swift
public protocol SchemaDerivable {
    static func schema() -> Schema
}

public protocol SchemaObjectDerivable {
    static func objectSchema() -> Schema.Field
}
```

Conform to `SchemaDerivable` on argument structs and implement `static func schema() -> Schema` explicitly; conformance does not synthesize a schema from stored properties. Use the result as `inputSchema`. `SchemaObjectDerivable` likewise requires an explicit `objectSchema()` implementation.

For a tool with no arguments, use `Schema.object([:])` to include `type: "object"` and an empty `properties` map. `Schema.RequiredSchema` is nested under `Schema`; `.required` and `.optional` can be inferred in the dictionary passed to `Schema.object`.

## MCPResourceDescriptor

Enum protocol. Each case represents a resource.

```swift
public protocol MCPResourceDescriptor: CaseIterable, Sendable {
    var uri: String { get }
    var name: String { get }
    var description: String { get }
    var mimeType: String { get }
}
```

Default implementations: `toolResultContent` property, `init?(uri:)` lookup. `toolResultContent` is a `ToolResult.Content` that embeds a resource with empty text, the URI, and MIME type; it does not load the resource's content. Use the registered `ResourceModule` to serve content for that URI.

## ResourceModule

```swift
public protocol ResourceModule: Sendable {
    associatedtype ResourceDescriptor: MCPResourceDescriptor
    func read(_ resource: ResourceDescriptor) -> [ResourceContent]
}
```

`read(_:)` is the only method to implement. Every `ResourceDescriptor` case is registered as a resource, and the registrar routes each read by URI. To read by URI yourself, use the failable descriptor `init?(uri:)` and then call `read(_:)`.

## ResourceContent

```swift
public struct ResourceContent: Sendable, Equatable {
    public let uri: String
    public let mimeType: String?
    public var textValue: String? { get }  // nil for binary content

    public static func text(_ text: String, uri: String, mimeType: String? = nil) -> ResourceContent
    public static func binary(_ data: Data, uri: String, mimeType: String? = nil) -> ResourceContent
}
```

Pass raw bytes to `binary`; they are base64-encoded when sent to the client.

## MCPPromptDescriptor

Enum protocol. Each case represents a prompt.

```swift
public protocol MCPPromptDescriptor: CaseIterable, Sendable {
    var name: String { get }
    var description: String { get }
    var arguments: [PromptArgument] { get }
}
```

Default implementation: `init?(name:)` lookup.

## PromptModule

```swift
public protocol PromptModule: Sendable {
    associatedtype PromptType: MCPPromptDescriptor
    func prompt(_ prompt: PromptType, arguments: [String: String]?) -> PromptResult
}
```

`prompt(_:arguments:)` is the only method to implement. Every `PromptType` case is registered as a prompt, and the registrar routes each request by name. To look up a prompt by name yourself, use the failable descriptor `init?(name:)` and then call `prompt(_:arguments:)`. Prompt arguments arrive as plain strings.

## PromptArgument, PromptMessage, PromptResult

```swift
public struct PromptArgument: Sendable, Equatable {
    public let name: String
    public let description: String?
    public let isRequired: Bool

    public init(name: String, description: String? = nil, isRequired: Bool = false)
}

public struct PromptMessage: Sendable, Equatable {
    public let text: String

    public static func user(_ text: String) -> PromptMessage
    public static func assistant(_ text: String) -> PromptMessage
}

public struct PromptResult: Sendable, Equatable {
    public let messages: [PromptMessage]
    public let description: String?

    public init(messages: [PromptMessage], description: String? = nil)
}
```

## Error Handling

### ToolError

String-backed enum protocol with automatic error code generation:

```swift
public protocol ToolError: Error, ToolErrorConvertible, ToolErrorDomain, RawRepresentable where RawValue == String {
    var messageOverride: String? { get }  // default: nil
}

public protocol ToolErrorDomain {
    static var domain: String { get }
}
```

Enum cases are auto-converted to snake_case error codes prefixed with the domain: `case readFailed` → `"profile.read_failed"`.

### withDetails

Add runtime context to errors:

```swift
func withDetails(_ details: [String: String], message: String? = nil) -> ContextualDomainError<Self>
```

### ToolErrorConvertible

Errors escaping a tool boundary should conform. The registrar converts them to JSON text containing `code`, `message`, and optional `details`, with `isError: true`. Translate errors from dependencies before they escape the handler: any other error is logged and returned the same way with the generic code `internal.unhandled`, and its description as the message. Preserve `CancellationError` when translating dependency errors: it is rethrown, so a cancelled request gets no response. The SDK's `MCPError` is also rethrown and becomes a JSON-RPC error, but the kit does not expose that type; use `ToolError` for your own failures.

```swift
public protocol ToolErrorConvertible: Error {
    func toErrorPayload(toolName: String) -> ToolManagerErrorPayload
}
```

### ToolArgumentError

Built-in error for argument validation:

```swift
public enum ToolArgumentError: Error {
    case decodingError(Error)
    case missingOrInvalid(String)
}
```

Thrown by the `requireString`, `requireBool`, and `decode` methods of `ToolArguments`. It conforms to `ToolErrorConvertible` and produces code `tool.argument_invalid` with tool and argument context.

## Registration Constraints

Tool names, resource URIs, and prompt names must each be unique across all registered features and capabilities. Duplicate identifiers trigger a precondition failure during registration. Keep each module's declared identifiers consistent with its descriptor cases.

Through the server registrars, an unknown tool returns `isError: true` with code `tool.unknown`; an unknown resource URI returns empty contents; an unknown prompt name returns no description and an empty message list.

## Migrating from 0.1

`import MCPServerKit` no longer re-exports swift-sdk, and no public signature uses an SDK type. Remove `import MCP` from code that only used it for the types below.

### Changed signatures

| 0.1 | 1.0 |
|-----|-----|
| `MCPToolDescriptor.inputSchema: Value` | `inputSchema: Schema` |
| `MCPToolDescriptor.annotations: Tool.Annotations` | `annotations: ToolAnnotations` |
| `ToolHandler.handle(_:arguments: [String: Value]?) -> CallTool.Result` | `handle(_:arguments: ToolArguments) -> ToolResult` |
| `Schema.object(_:) -> Value` | `Schema.object(_:) -> Schema` |
| `SchemaDerivable.schema() -> Value` | `schema() -> Schema` |
| `MCPResourceDescriptor.toolResultContent: Tool.Content` | `toolResultContent: ToolResult.Content` |
| `ResourceModule.read(_:) -> [Resource.Content]` | `read(_:) -> [ResourceContent]` |
| `MCPPromptDescriptor.arguments: [Prompt.Argument]` | `arguments: [PromptArgument]` |
| `PromptModule.prompt(_:arguments:) -> GetPrompt.Result` | `prompt(_:arguments:) -> PromptResult` |

### Content constructors

| 0.1 | 1.0 |
|-----|-----|
| `CallTool.Result(content: [.text(text: message, annotations: nil, _meta: nil)])` | `ToolResult.text(message)` |
| `Tool.Content.resource(resource: content)` | `ToolResult.Content.resource(content)` with a `ResourceContent` value |
| `Resource.Content.text(text, uri: uri, mimeType: mimeType)` | `ResourceContent.text(text, uri: uri, mimeType: mimeType)` |
| `Prompt.Message.user(.text(text: message))` | `PromptMessage.user(message)` |

### Argument helpers

These moved from `ToolHandlerHelpers` to `ToolArguments`. `encodePayload(_:formatting:)` is unchanged.

| 0.1 | 1.0 |
|-----|-----|
| `requireString(arguments, key: "name")` | `arguments.requireString("name")` |
| `optionalString(arguments, key: "name")` | `arguments.optionalString("name")` |
| `requireBool(arguments, key: "flag")` | `arguments.requireBool("flag")` |
| `intValue(from: arguments?["count"])` | `arguments.optionalInt("count")` |
| `decodeArguments(Args.self, from: arguments)` | `arguments.decode(Args.self)` |
| `arguments?["name"] != nil` | `arguments.contains("name")` |

### Removed from the public API

| 0.1 | 1.0 |
|-----|-----|
| `FeatureCapability.tool`, `ToolModule` | Internal. Implement `ToolHandler` and pass it to `FeatureCapability`. |
| `MCPResourceDescriptor.resource`, `ResourceModule.resources` | Internal. Use the descriptor's own properties and `allCases`. |
| `ResourceModule.readContent(for:)`, `resolveResource(from:)` | Use the descriptor's `init?(uri:)`, then `read(_:)`. |
| `MCPPromptDescriptor.prompt`, `PromptModule.prompts` | Internal. Use the descriptor's own properties and `allCases`. |
| `PromptModule.getPrompt(name:arguments:)`, `resolvePrompt(from:)` | Use the descriptor's `init?(name:)`, then `prompt(_:arguments:)`. |
| Re-exported SDK types, including `MCPError` | Use the kit's types, and `ToolError` for failures. |
