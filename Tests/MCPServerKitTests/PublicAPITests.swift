import Testing
import MCPServerKit

/// Uses the kit the way a client does: no `@testable` and no `import MCP`.
/// If this file stops compiling, the public API has started to require the SDK.
struct PublicAPITests {
    @Test
    func `Client can assemble a feature from its own types`() {
        let sut = FeatureModule(capabilities: [
            .init(handler: NoteToolHandler(), resources: [NoteResourceModule()], prompts: [NotePromptModule()])
        ])

        #expect(sut.capabilities.count == 1)
        #expect(sut.capabilities.first?.resources.count == 1)
        #expect(sut.capabilities.first?.prompts.count == 1)
    }

    @Test
    func `Client can call its handler with encoded arguments`() async throws {
        let title = "Groceries"
        let arguments = try ToolArguments(encoding: ["title": title])

        let result = try await NoteToolHandler().handle(.add, arguments: arguments)

        #expect(result == .text("Added \(title)"))
    }

    @Test
    func `Client can decode arguments into its own type`() async throws {
        let title = "Groceries"
        let arguments = try ToolArguments(encoding: NoteArguments(title: title, count: 2))

        let result = try await NoteToolHandler().handle(.addMany, arguments: arguments)

        #expect(result.content.first?.textValue == "Added 2 of \(title)")
    }

    @Test
    func `Client receives an argument error when a required argument is missing`() async {
        await #expect(throws: ToolArgumentError.self) {
            try await NoteToolHandler().handle(.add, arguments: .init())
        }
    }

    @Test
    func `Client can read its own resource content`() throws {
        let resource = try #require(NoteResource(uri: "notes://guide"))

        let content = NoteResourceModule().read(resource)

        #expect(content == [.text("Keep notes short.", uri: "notes://guide", mimeType: "text/plain")])
    }

    @Test
    func `Client can build its own prompt result`() throws {
        let prompt = try #require(NotePrompt(name: "summarize_note"))

        let result = NotePromptModule().prompt(prompt, arguments: ["title": "Groceries"])

        #expect(result.messages == [.user("Summarize Groceries.")])
    }
}


// MARK: - Tool
private extension PublicAPITests {
    struct NoteArguments: Codable, SchemaDerivable {
        let title: String
        let count: Int

        static func schema() -> Schema {
            return .object([
                "title": .required(.string(description: "The note's title")),
                "count": .required(.int(description: "How many to add", minimum: 1))
            ])
        }
    }

    enum NoteTool: MCPToolDescriptor {
        case add
        case addMany

        var name: String {
            switch self {
            case .add:
                return "add_note"
            case .addMany:
                return "add_notes"
            }
        }

        var description: String? {
            return "Adds notes"
        }

        var inputSchema: Schema {
            switch self {
            case .add:
                return .object(["title": .required(.string(description: "The note's title"))])
            case .addMany:
                return NoteArguments.schema()
            }
        }

        var annotations: ToolAnnotations {
            return .init(title: "Add Notes", readOnlyHint: false)
        }
    }

    struct NoteToolHandler: ToolHandler {
        func handle(_ descriptor: NoteTool, arguments: ToolArguments) async throws -> ToolResult {
            switch descriptor {
            case .add:
                return .text("Added \(try arguments.requireString("title"))")
            case .addMany:
                let note = try arguments.decode(NoteArguments.self)

                return .text("Added \(note.count) of \(note.title)")
            }
        }
    }
}


// MARK: - Resource
private extension PublicAPITests {
    enum NoteResource: MCPResourceDescriptor {
        case guide

        var uri: String { "notes://guide" }
        var name: String { "Note Guide" }
        var description: String { "How to write notes" }
        var mimeType: String { "text/plain" }
    }

    struct NoteResourceModule: ResourceModule {
        func read(_ resource: NoteResource) -> [ResourceContent] {
            return [.text("Keep notes short.", uri: resource.uri, mimeType: resource.mimeType)]
        }
    }
}


// MARK: - Prompt
private extension PublicAPITests {
    enum NotePrompt: MCPPromptDescriptor {
        case summarize

        var name: String { "summarize_note" }
        var description: String { "Summarizes a note" }
        var arguments: [PromptArgument] { [.init(name: "title", isRequired: true)] }
    }

    struct NotePromptModule: PromptModule {
        func prompt(_ prompt: NotePrompt, arguments: [String: String]?) -> PromptResult {
            return .init(messages: [.user("Summarize \(arguments?["title"] ?? "the note").")])
        }
    }
}
