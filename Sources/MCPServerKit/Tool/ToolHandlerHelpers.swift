import Foundation

/// Provides a helper that encodes a payload as JSON text for a tool result.
public protocol ToolHandlerHelpers: Sendable { }

// MARK: - Default Implementations
public extension ToolHandlerHelpers {
    func encodePayload<T: Encodable>(_ payload: T, formatting: PayloadFormatting = .compact) -> String {
        let encoder = JSONEncoder()
        switch formatting {
        case .compact:
            encoder.outputFormatting = [.sortedKeys]
        case .prettyPrinted:
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        }

        return (try? String(decoding: encoder.encode(payload), as: UTF8.self)) ?? "{\"message\":\"Failed to encode payload\"}"
    }
}
