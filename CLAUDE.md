# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**MCPServerKit** is a Swift package for building local MCP (Model Context Protocol) servers on top of the official [swift-sdk](https://github.com/modelcontextprotocol/swift-sdk). Clients describe tools, resources, and prompts as `CaseIterable` descriptor enums, implement the domain logic in handler/module conformers, group them into `FeatureCapability` / `FeatureModule` values, and hand those to `LocalMCPServer`, which registers everything and serves over stdio.

## Build & Test Commands

```bash
swift build
swift test
```

`.github/workflows/ci.yml` runs these commands for pull requests targeting `main`, using macOS 15 and Xcode 26.3.

## Architecture

```
LocalMCPServer                  // wiring + stdio transport + ServiceLifecycle shutdown
  └── [FeatureModule]           // one per domain
        └── [FeatureCapability] // one per workflow
              ├── ToolHandler       (MCPToolDescriptor)
              ├── [ResourceModule]  (MCPResourceDescriptor)
              └── [PromptModule]    (MCPPromptDescriptor)
```

- `ToolRegistrar` / `ResourceRegistrar` / `PromptRegistrar` (internal) register one list handler and one call/read/get handler each, routing by name or URI. Duplicate names/URIs are a `preconditionFailure`.
- `LocalMCPServer` uses the SDK's `StdioTransport` directly. `InitializeHandshakeTests.swift` covers initialization with object-valued client capabilities.
- `MCPLifecycleService` starts the server and calls `waitUntilFinished()` without sending tool, resource, or prompt list-change notifications on startup. Graceful shutdown stops the server.
- Errors escaping a tool should conform to `ToolErrorConvertible`. `CancellationError` and `MCPError` are rethrown to the SDK; anything else is logged and returned as an `isError` result with code `internal.unhandled`. `ToolError` gives domain-prefixed snake_case codes.
- **Public signatures never use swift-sdk types**, so consumers only `import MCPServerKit` and an SDK upgrade stays an internal change. Every file in `Sources/` that needs the SDK uses `internal import MCP`, which makes the compiler reject SDK types in public signatures. Never use a plain or `@_exported` import of `MCP` there.
- `FeatureCapability` wraps its `ToolHandler` in an internal `ToolModule`. Handlers accept `ToolArguments` and return `ToolResult`. The descriptor's `Schema` is advertised to clients. Handlers are responsible for validating inputs and can use typed accessors or `decode(_:)` to read them.
- `ResourceModule.read(_:)` returns `[ResourceContent]`, and `PromptModule.prompt(_:arguments:)` returns `PromptResult`. Their registrars convert these results to SDK responses.
- `Conversion/` holds the internal, one-way conversions from the kit's types to SDK types, one `<Type>+MCP.swift` file per type. Besides those, only registrars, descriptor and module internals, the `Schema` and `ToolArguments` internals, and `LocalServer/` touch SDK types.
- `PublicAPITests.swift` uses the kit as a client does, with no `@testable` and no `import MCP`. Keep it that way; other tests may import `MCP` to check SDK values.

## Development Notes

- Swift 6.0+, macOS 15+ (see Package.swift)
- Depends on `swift-sdk` (MCP) 1.0.0 or later in the 1.x series and `swift-service-lifecycle`

## Claude Code Skill

The API reference skill for this package lives here, in `Skills/mcp-server-kit/`, and is served by the public `nn-skills-marketplace` marketplace as `mcp-server-kit@nn-skills-marketplace`. It was moved out of `NobadiScripts` so the API and its documentation change together: **any PR that changes the public API must update `Skills/mcp-server-kit/` in the same PR.**

- `Skills/` is not a SwiftPM target; it ships only through the marketplace.
- The skill covers API reference; server structure and scaffolding belong to `nn-mcp-architecture`, which uses `nnscaffold` to create servers, features, and capabilities.
- `Skills/mcp-server-kit/.claude-plugin/plugin.json` carries a `version` that the release tooling sets to the release tag. Claude Code keys its plugin cache on that version, so it must match the tag the marketplace `ref` points at; a release that moves the tag without the version can keep serving the previous cached docs.
- Code in `Examples.md` and `ResourceToolPattern.md` is what consumers copy. When the API or the swift-sdk dependency changes, re-check that those snippets still compile.

## Releasing

The `mcp-server-kit` entry in `nn-skills-marketplace` is pinned to a release tag (`ref`). **Skill changes reach users when a release is tagged.** A doc fix merged to `main` is invisible until the next tag.

Update the marketplace entry's `ref` manually to the release tag so the marketplace serves the matching docs. This repository has no tag-triggered workflow for that update.
