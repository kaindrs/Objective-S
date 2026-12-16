import XCTest
@testable import ObjectiveS

@MainActor
final class ConcurrencyTests: XCTestCase {
    func testAsyncDeliversResultOnMainThread() async {
        let expectation = expectation(description: "completion")
        let handle = OSTask.async({
            OSResult.success("done")
        }, completion: { result in
            XCTAssertTrue(Thread.isMainThread)
            XCTAssertTrue(result.isSuccess)
            XCTAssertEqual(result.value as? String, "done")
            expectation.fulfill()
        })
        XCTAssertFalse(handle.isCancelled)
        await fulfillment(of: [expectation], timeout: 2)
    }

    func testRunExecutesWork() async {
        let expectation = expectation(description: "work")
        let handle = OSTask.run {
            expectation.fulfill()
        }
        XCTAssertNotNil(handle)
        await fulfillment(of: [expectation], timeout: 2)
    }

    func testMainRunsOnMainThread() async {
        let expectation = expectation(description: "main")
        let handle = OSTask.main {
            XCTAssertTrue(Thread.isMainThread)
            expectation.fulfill()
        }
        XCTAssertNotNil(handle)
        await fulfillment(of: [expectation], timeout: 2)
    }

    func testSleepCompletesOnMainThread() async {
        let expectation = expectation(description: "sleep")
        let handle = OSTask.sleep(seconds: 0.05) {
            XCTAssertTrue(Thread.isMainThread)
            expectation.fulfill()
        }
        XCTAssertNotNil(handle)
        await fulfillment(of: [expectation], timeout: 2)
    }

    func testCancelPreventsSleepCompletion() async {
        let inverted = expectation(description: "no completion")
        inverted.isInverted = true
        let handle = OSTask.sleep(seconds: 0.15) {
            inverted.fulfill()
        }
        handle.cancel()
        handle.cancel()
        XCTAssertTrue(handle.isCancelled)
        await fulfillment(of: [inverted], timeout: 0.35)
    }
}
