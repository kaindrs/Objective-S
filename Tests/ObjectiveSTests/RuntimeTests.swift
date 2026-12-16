import XCTest
@testable import ObjectiveS

final class RuntimeTests: XCTestCase {
    func testVersionMetadata() {
        XCTAssertEqual(OSVersion.string, "0.1.0")
        XCTAssertEqual(OSVersion.inceptionDate, "2016-09-09T21:30:12Z")
    }

    func testResultSuccess() {
        let result = OSResult.success("payload")
        XCTAssertTrue(result.isSuccess)
        XCTAssertEqual(result.value as? String, "payload")
        XCTAssertNil(result.error)
        XCTAssertEqual(result.valueOr("fallback") as? String, "payload")
    }

    func testResultFailure() {
        let error = NSError(domain: "test", code: 7)
        let result = OSResult.failure(error)
        XCTAssertFalse(result.isSuccess)
        XCTAssertNil(result.value)
        XCTAssertEqual(result.error, error)
        XCTAssertEqual(result.valueOr("fallback") as? String, "fallback")
    }

    func testResultFailureMessage() {
        let result = OSResult.failure(message: "boom")
        XCTAssertFalse(result.isSuccess)
        XCTAssertEqual(result.error?.domain, "ObjectiveS.OSResult")
        XCTAssertEqual(result.error?.localizedDescription, "boom")
    }

    func testOptionSome() {
        let option = OSOption.some(42)
        XCTAssertTrue(option.isSome)
        XCTAssertEqual(option.value as? Int, 42)
        var observed: Int?
        option.ifSome { observed = $0 as? Int }
        XCTAssertEqual(observed, 42)
        let mapped = option.map { ($0 as? Int ?? 0) + 1 }
        XCTAssertEqual(mapped.value as? Int, 43)
    }

    func testOptionNone() {
        let option = OSOption.none()
        XCTAssertFalse(option.isSome)
        XCTAssertNil(option.value)
        var called = false
        option.ifSome { _ in called = true }
        XCTAssertFalse(called)
        let mapped = option.map { _ in "nope" }
        XCTAssertFalse(mapped.isSome)
    }
}
