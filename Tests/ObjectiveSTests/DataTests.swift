import XCTest
@testable import ObjectiveS

final class JSONTests: XCTestCase {
    func testEncodeObject() {
        let result = OSJSON.string(from: ["b": 2, "a": 1] as [String: Int])
        XCTAssertTrue(result.isSuccess)
        XCTAssertEqual(result.value as? String, #"{"a":1,"b":2}"#)
    }

    func testEncodeData() {
        let result = OSJSON.data(withObject: [1, 2, 3])
        XCTAssertTrue(result.isSuccess)
        let data = result.value as? Data
        XCTAssertNotNil(data)
        XCTAssertEqual(String(data: data ?? Data(), encoding: .utf8), "[1,2,3]")
    }

    func testDecodeData() {
        let data = Data(#"{"name":"Objective-S","count":2}"#.utf8)
        let result = OSJSON.object(from: data)
        XCTAssertTrue(result.isSuccess)
        let object = result.value as? [String: Any]
        XCTAssertEqual(object?["name"] as? String, "Objective-S")
        XCTAssertEqual(object?["count"] as? Int, 2)
    }

    func testDecodeString() {
        let result = OSJSON.object(fromJSON: #"["a","b"]"#)
        XCTAssertTrue(result.isSuccess)
        XCTAssertEqual(result.value as? [String], ["a", "b"])
    }

    func testDecodeInvalidJSONFails() {
        let result = OSJSON.object(fromJSON: "{not json")
        XCTAssertFalse(result.isSuccess)
        XCTAssertNotNil(result.error)
    }

    func testEncodeUnsupportedObjectFails() {
        let result = OSJSON.data(withObject: Date())
        XCTAssertFalse(result.isSuccess)
        XCTAssertNotNil(result.error)
    }
}

@available(macOS 14.0, iOS 17.0, *)
@MainActor
final class StoreTests: XCTestCase {
    func testInMemoryStoreRoundTrip() throws {
        let store = try OSStore.openInMemory()
        try store.save(identifier: "b", payload: Data("second".utf8))
        try store.save(identifier: "a", payload: Data("first".utf8))
        XCTAssertEqual(try store.allIdentifiers(), ["a", "b"])
        XCTAssertEqual(try store.payload(forIdentifier: "a"), Data("first".utf8))

        // Upsert replaces the existing record.
        try store.save(identifier: "a", payload: Data("updated".utf8))
        XCTAssertEqual(try store.payload(forIdentifier: "a"), Data("updated".utf8))
        XCTAssertEqual(try store.allIdentifiers(), ["a", "b"])

        try store.remove(identifier: "a")
        XCTAssertEqual(try store.allIdentifiers(), ["b"])
        XCTAssertThrowsError(try store.payload(forIdentifier: "a")) { error in
            let nsError = error as NSError
            XCTAssertEqual(nsError.domain, "ObjectiveS.OSStore")
            XCTAssertEqual(nsError.code, 404)
        }

        try store.removeAll()
        XCTAssertEqual(try store.allIdentifiers(), [])
    }
}
