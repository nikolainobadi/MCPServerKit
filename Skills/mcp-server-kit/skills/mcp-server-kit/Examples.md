# MCPServerKit Examples

Use `import MCPServerKit` in each Swift file that uses these APIs.

## Tool Descriptor + Handler

```swift
enum GreetingToolDescriptor {
    case greet
    case farewell
}

extension GreetingToolDescriptor: MCPToolDescriptor {
    var name: String {
        switch self {
        case .greet: return "greet_user"
        case .farewell: return "farewell_user"
        }
    }

    var description: String? {
        switch self {
        case .greet: return "Greet a user by name"
        case .farewell: return "Say goodbye to a user"
        }
    }

    var inputSchema: Schema {
        switch self {
        case .greet:
            return Schema.object([
                "name": .required(.string(description: "The user's name")),
                "formal": .optional(.bool(description: "Use formal greeting"))
            ])
        case .farewell:
            return Schema.object([
                "name": .required(.string(description: "The user's name"))
            ])
        }
    }

    var annotations: ToolAnnotations {
        switch self {
        case .greet:
            return .init(title: "Greet User", readOnlyHint: true, destructiveHint: false, idempotentHint: true, openWorldHint: false)
        case .farewell:
            return .init(title: "Farewell User", readOnlyHint: true, destructiveHint: false, idempotentHint: true, openWorldHint: false)
        }
    }
}
```

```swift
struct GreetingToolHandler: ToolHandler {
    typealias Descriptor = GreetingToolDescriptor

    func handle(_ descriptor: GreetingToolDescriptor, arguments: ToolArguments) async throws -> ToolResult {
        switch descriptor {
        case .greet:
            let name = try arguments.requireString("name")
            let formal = (try? arguments.requireBool("formal")) ?? false
            let greeting = formal ? "Good day, \(name)." : "Hey \(name)!"
            return .text(greeting)
        case .farewell:
            let name = try arguments.requireString("name")
            return .text("Goodbye, \(name)!")
        }
    }
}
```

## Calling a Handler Directly

In an async throwing test, construct the arguments and call the handler from the preceding example.

```swift
let arguments = try ToolArguments(encoding: ["name": "Ada"])
let result = try await GreetingToolHandler().handle(.greet, arguments: arguments)
// result.content.first?.textValue == "Hey Ada!"
```

## SchemaDerivable Arguments

```swift
struct AddItemArguments: Codable, SchemaDerivable {
    let title: String
    let count: Int
    let tags: [String]?

    static func schema() -> Schema {
        Schema.object([
            "title": .required(.string(description: "Item title")),
            "count": .required(.int(description: "Number of items", minimum: 1)),
            "tags": .optional(.array(of: .string(), description: "Optional tags"))
        ])
    }
}

// In descriptor:
var inputSchema: Schema {
    switch self {
    case .addItem: return AddItemArguments.schema()
    }
}

// In handler:
case .addItem:
    let args = try arguments.decode(AddItemArguments.self)
```

## Resource

```swift
enum GuideResourceDescriptor {
    case styleguide
    case apiDocs
}

extension GuideResourceDescriptor: MCPResourceDescriptor {
    var uri: String {
        switch self {
        case .styleguide: return "docs://guides/style"
        case .apiDocs: return "docs://guides/api"
        }
    }

    var name: String {
        switch self {
        case .styleguide: return "Style Guide"
        case .apiDocs: return "API Documentation"
        }
    }

    var description: String {
        switch self {
        case .styleguide: return "Code style conventions"
        case .apiDocs: return "API endpoint documentation"
        }
    }

    var mimeType: String { "text/plain" }
}
```

```swift
struct GuideResourceModule: ResourceModule {
    typealias ResourceDescriptor = GuideResourceDescriptor

    func read(_ resource: GuideResourceDescriptor) -> [ResourceContent] {
        switch resource {
        case .styleguide:
            return [.text("Use 4-space indentation...", uri: resource.uri, mimeType: resource.mimeType)]
        case .apiDocs:
            return [.text("GET /api/v1/items...", uri: resource.uri, mimeType: resource.mimeType)]
        }
    }
}
```

## Prompt

```swift
enum ReviewPromptDescriptor {
    case codeReview
}

extension ReviewPromptDescriptor: MCPPromptDescriptor {
    var name: String {
        switch self {
        case .codeReview: return "code_review"
        }
    }

    var description: String {
        switch self {
        case .codeReview: return "Review code for best practices"
        }
    }

    var arguments: [PromptArgument] {
        switch self {
        case .codeReview:
            return [.init(name: "language", description: "Programming language", isRequired: true)]
        }
    }
}
```

```swift
struct ReviewPromptModule: PromptModule {
    typealias PromptType = ReviewPromptDescriptor

    func prompt(_ prompt: ReviewPromptDescriptor, arguments: [String: String]?) -> PromptResult {
        switch prompt {
        case .codeReview:
            let language = arguments?["language"] ?? "Swift"
            return .init(messages: [
                .user("Review this \(language) code for best practices.")
            ], description: "Code review prompt")
        }
    }
}
```

## ToolError

```swift
enum ItemToolError: String, ToolError {
    static let domain = "item"

    case notFound       // → "item.not_found"
    case duplicateTitle // → "item.duplicate_title"

    var messageOverride: String? {
        switch self {
        case .notFound: return "Item not found."
        case .duplicateTitle: return nil  // uses default: "Duplicate Title"
        }
    }
}

// Throwing:
throw ItemToolError.notFound

// With runtime details:
throw ItemToolError.notFound.withDetails(["id": itemId], message: "Item '\(itemId)' not found.")
```

## Feature Assembly

```swift
enum ItemFeature {
    static func module(service: ItemService) -> FeatureModule {
        .init(capabilities: [
            .init(handler: ItemReadToolHandler(reader: service)),
            .init(handler: ItemWriteToolHandler(writer: service), resources: [GuideResourceModule()]),
            .init(handler: ItemSearchToolHandler(searcher: service), prompts: [ReviewPromptModule()])
        ])
    }
}
```

## Entry Point

```swift
@main
struct MyServer {
    static func main() async throws {
        let service = ItemService()
        let server = LocalMCPServer(
            name: "MyServer",
            version: "1.0.0",
            features: [ItemFeature.module(service: service)]
        )
        try await server.start()
    }
}
```
