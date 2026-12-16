import XCTest
@testable import ObjectiveS

final class ObserveTests: XCTestCase {
    func testPublisherDeliversToSubscribers() {
        let publisher = OSPublisher()
        var first: [Int] = []
        var second: [Int] = []
        let firstSubscription = publisher.sink { first.append($0 as? Int ?? -1) }
        let secondSubscription = publisher.sink { second.append($0 as? Int ?? -1) }
        publisher.send(1)
        publisher.send(2)
        XCTAssertEqual(first, [1, 2])
        XCTAssertEqual(second, [1, 2])
        XCTAssertFalse(firstSubscription.isCancelled)
        firstSubscription.cancel()
        XCTAssertTrue(firstSubscription.isCancelled)
        publisher.send(3)
        XCTAssertEqual(first, [1, 2])
        XCTAssertEqual(second, [1, 2, 3])
        secondSubscription.cancel()
    }

    func testObservableDeliversCurrentAndChanges() {
        let observable = OSObservable(0)
        XCTAssertEqual(observable.value as? Int, 0)
        var seen: [Int] = []
        let subscription = observable.observe { seen.append($0 as? Int ?? -1) }
        XCTAssertEqual(seen, [0])
        observable.value = 5
        XCTAssertEqual(observable.value as? Int, 5)
        XCTAssertEqual(seen, [0, 5])
        subscription.cancel()
        observable.value = 9
        XCTAssertEqual(seen, [0, 5])
    }
}
