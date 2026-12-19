# ResourceTool Pattern

Tool paired with static reference content delivered via MCP resource URI. Replace `{Name}` placeholders with the actual capability name.

## Tool Descriptor

```swift
import MCPServerKit

enum {Name}ToolDescriptor {
    case {toolCase}
}

extension {Name}ToolDescriptor: MCPToolDescriptor {
    var name: String {
        switch self {
        case .{toolCase}:
            return "{tool_snake_name}"
        }
    }

    var description: String? {
        switch self {
        case .{toolCase}:
            return "{Description}"
        }
    }

    var inputSchema: Schema {
        switch self {
        case .{toolCase}:
            return Schema.object([:])
        }
    }

    var annotations: ToolAnnotations {
        switch self {
        case .{toolCase}:
            return .init(title: "{Title}", readOnlyHint: true, destructiveHint: false, idempotentHint: true, openWorldHint: false)
        }
    }
}
```

## Tool Handler

```swift
import MCPServerKit

struct {Name}ToolHandler {
    private let provider: any {Name}Provider

    init(provider: any {Name}Provider) {
        self.provider = provider
    }
}

extension {Name}ToolHandler: ToolHandler {
    typealias Descriptor = {Name}ToolDescriptor

    func handle(_ descriptor: Descriptor, arguments: ToolArguments) async throws -> ToolResult {
        switch descriptor {
        case .{toolCase}:
            let result = try provider.provide{Name}()
            return .text(result)
        }
    }
}
```

## Resource Descriptor

```swift
import MCPServerKit

enum {Name}ResourceDescriptor {
    case rules
}

extension {Name}ResourceDescriptor: MCPResourceDescriptor {
    var uri: String {
        switch self {
        case .rules:
            return "{scheme}://rules/\(name)"
        }
    }

    var name: String {
        switch self {
        case .rules:
            return "{resource_snake_name}"
        }
    }

    var description: String {
        switch self {
        case .rules:
            return "{Description of the resource content}"
        }
    }

    var mimeType: String {
        switch self {
        case .rules:
            return "text/markdown"
        }
    }
}
```

## Resource Module

```swift
import MCPServerKit

struct {Name}ResourceModule: ResourceModule {
    typealias ResourceDescriptor = {Name}ResourceDescriptor

    func read(_ resource: {Name}ResourceDescriptor) -> [ResourceContent] {
        switch resource {
        case .rules:
            return [.text({Name}Rules.content, uri: resource.uri, mimeType: resource.mimeType)]
        }
    }
}
```

## Static Content

```swift
enum {Name}Rules {
    static let content = """
    # {Title}

    {Markdown rules content here}
    """
}
```

## Protocol

```swift
protocol {Name}Provider: Sendable {
    func provide{Name}() throws -> String
}
```

Errors thrown by the provider should conform to `ToolErrorConvertible`, so the provider's conformer translates dependency errors before they reach the handler; other errors get the generic code `internal.unhandled`, except `CancellationError`, which must propagate. Preserve it when translating dependency errors (see `ApiReference.md`).

Registering the resource module makes its content available at the descriptor URI. To include the URI and MIME type alongside the provider's text, replace `return .text(result)` in the handler with the following. The resource item has empty text. Clients can read its body separately from the registered module.

```swift
return .init(content: [.text(result), {Name}ResourceDescriptor.rules.toolResultContent])
```

## Wiring

```swift
.init(handler: {Name}ToolHandler(provider: backend), resources: [{Name}ResourceModule()])
```
