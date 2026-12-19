internal import MCP

/// A protocol representing a logical group of MCP resources.
///
/// Conforming types provide content for the resources described by their `ResourceDescriptor` enum.
/// Every case of that enum is registered as a resource, and reads are routed to the module by URI.
public protocol ResourceModule: Sendable {
    /// The enum type describing the resources owned by this module.
    associatedtype ResourceDescriptor: MCPResourceDescriptor

    /// Returns the content for a resource.
    ///
    /// - Parameter resource: The resolved resource descriptor.
    /// - Returns: The content of the resource.
    func read(_ resource: ResourceDescriptor) -> [ResourceContent]
}

// MARK: - Registration
extension ResourceModule {
    /// The resources owned by this module, derived from `ResourceDescriptor.allCases`.
    var resources: [Resource] {
        return ResourceDescriptor.allCases.map(\.resource)
    }

    /// Resolves a resource URI to its corresponding `ResourceDescriptor` case.
    ///
    /// - Parameter uri: The resource URI to resolve.
    /// - Returns: The matching `ResourceDescriptor` case.
    ///
    /// - Precondition: `ResourceRegistrar` guarantees that this method is only called
    ///   with URIs owned by this module. A mismatch indicates a programmer error.
    func resolveResource(from uri: String) -> ResourceDescriptor {
        guard let resource = ResourceDescriptor(uri: uri) else {
            fatalError("ResourceRegistrar routed unknown URI '\(uri)' to \(Self.self)")
        }
        
        return resource
    }

    /// Resolves the URI and delegates to `read(_:)`.
    ///
    /// - Parameter uri: The URI of a resource owned by this module.
    /// - Returns: The content of the resource.
    func readContent(for uri: String) -> [ResourceContent] {
        let resource = resolveResource(from: uri)
        
        return read(resource)
    }
}
