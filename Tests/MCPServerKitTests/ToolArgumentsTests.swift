import Testing
import MCP
@testable import MCPServerKit

struct ToolArgumentsTests {
    @Test
    func `Required string returns the provided text`() throws {
        let name = "Ada"
        let sut = makeSUT(["name": .string(name)])

        let value = try sut.requireString("name")

        #expect(value == name)
    }

    @Test(arguments: [nil, ["name": Value.int(7)], ["other": Value.string("Ada")]])
    func `Required string rejects a missing or non text argument`(values: [String: Value]?) throws {
        let sut = makeSUT(values)

        let error = #expect(throws: ToolArgumentError.self) {
            try sut.requireString("name")
        }

        let thrown = try #require(error)
        guard case .missingOrInvalid(let key) = thrown else {
            Issue.record("Expected missingOrInvalid, got \(thrown)")
            return
        }
        #expect(key == "name")
    }

    @Test
    func `Optional string returns the provided text`() {
        let name = "Ada"
        let sut = makeSUT(["name": .string(name)])

        #expect(sut.optionalString("name") == name)
    }

    @Test
    func `Optional string is absent when the argument is missing`() {
        let sut = makeSUT(["other": .string("Ada")])

        #expect(sut.optionalString("name") == nil)
    }

    @Test(arguments: [true, false])
    func `Required bool returns the provided flag`(flag: Bool) throws {
        let sut = makeSUT(["formal": .bool(flag)])

        let value = try sut.requireBool("formal")

        #expect(value == flag)
    }

    @Test
    func `Required bool rejects a non boolean argument`() {
        let sut = makeSUT(["formal": .string("true")])

        #expect(throws: ToolArgumentError.self) {
            try sut.requireBool("formal")
        }
    }
}


// MARK: - Presence
extension ToolArgumentsTests {
    @Test(arguments: [Value.string("Ada"), Value.null])
    func `Sent arguments are present even when null`(value: Value) {
        let sut = makeSUT(["name": value])

        #expect(sut.contains("name"))
    }

    @Test(arguments: [nil, ["other": Value.string("Ada")]])
    func `Arguments that were not sent are not present`(values: [String: Value]?) {
        let sut = makeSUT(values)

        #expect(!sut.contains("name"))
    }
}


// MARK: - Integers
extension ToolArgumentsTests {
    @Test(arguments: [Value.int(3), Value.double(3.0)])
    func `Whole numbers are read as integers`(value: Value) {
        let sut = makeSUT(["count": value])

        #expect(sut.optionalInt("count") == 3)
    }

    @Test(arguments: [Value.double(2.5), Value.string("3"), Value.null])
    func `Fractional and non numeric values are not integers`(value: Value) {
        let sut = makeSUT(["count": value])

        #expect(sut.optionalInt("count") == nil)
    }

    @Test(arguments: [1e19, -1e19, Double.infinity, Double.nan])
    func `Numbers outside the integer range are not integers`(number: Double) {
        let sut = makeSUT(["count": .double(number)])

        #expect(sut.optionalInt("count") == nil)
    }

    @Test
    func `Absent arguments are not integers`() {
        let sut = makeSUT(nil)

        #expect(sut.optionalInt("count") == nil)
    }
}


// MARK: - Decoding
extension ToolArgumentsTests {
    @Test
    func `Arguments decode into the requested type`() throws {
        let title = "Notebook"
        let count = 2
        let sut = makeSUT(["title": .string(title), "count": .int(count)])

        let decoded = try sut.decode(ItemArguments.self)

        #expect(decoded == ItemArguments(title: title, count: count))
    }

    @Test
    func `Absent arguments decode as an empty object`() throws {
        let sut = makeSUT(nil)

        let decoded = try sut.decode(OptionalArguments.self)

        #expect(decoded.note == nil)
    }

    @Test
    func `Arguments that do not match the type throw a decoding error`() throws {
        let sut = makeSUT(["title": .string("Notebook")])

        let error = #expect(throws: ToolArgumentError.self) {
            try sut.decode(ItemArguments.self)
        }

        let thrown = try #require(error)
        guard case .decodingError = thrown else {
            Issue.record("Expected decodingError, got \(thrown)")
            return
        }
    }
}


// MARK: - Creation
extension ToolArgumentsTests {
    @Test
    func `Default arguments are empty`() {
        #expect(ToolArguments().values.isEmpty)
    }

    @Test
    func `Encoding a type keeps its fields as arguments`() throws {
        let sut = try ToolArguments(encoding: ItemArguments(title: "Notebook", count: 2))

        #expect(sut.values == ["title": .string("Notebook"), "count": .int(2)])
    }

    @Test
    func `Encoding a dictionary keeps explicit nulls`() throws {
        let source: [String: String?] = ["name": "Ada", "note": nil]

        let sut = try ToolArguments(encoding: source)

        #expect(sut.values == ["name": .string("Ada"), "note": .null])
    }

    @Test
    func `Encoding a list is rejected`() {
        #expect(throws: (any Error).self) {
            try ToolArguments(encoding: ["Ada", "Grace"])
        }
    }

    @Test
    func `Encoding a single value is rejected`() {
        #expect(throws: (any Error).self) {
            try ToolArguments(encoding: "Ada")
        }
    }
}


// MARK: - Test Doubles
extension ToolArgumentsTests {
    struct ItemArguments: Codable, Equatable {
        let title: String
        let count: Int
    }

    struct OptionalArguments: Decodable {
        let note: String?
    }
}


// MARK: - SUT
private extension ToolArgumentsTests {
    func makeSUT(_ values: [String: Value]?) -> ToolArguments {
        return ToolArguments(values: values)
    }
}
