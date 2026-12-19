internal import MCP

extension ResourceContent {
    /// The swift-sdk representation of this content.
    var mcpContent: Resource.Content {
        switch body {
        case .text(let text):
            return .text(text, uri: uri, mimeType: mimeType)
        case .binary(let data):
            return .binary(data, uri: uri, mimeType: mimeType)
        }
    }
}
