import XCTest
@testable import ObjectiveS

@MainActor
final class KitTests: XCTestCase {
    func testProductFetchEmptyListCompletes() async {
        let expectation = expectation(description: "fetch")
        let handle = OSProduct.fetch([]) { products, error in
            XCTAssertTrue(Thread.isMainThread)
            XCTAssertNil(error)
            XCTAssertEqual(products?.count, 0)
            expectation.fulfill()
        }
        XCTAssertNotNil(handle)
        await fulfillment(of: [expectation], timeout: 5)
    }

    func testChartDatum() {
        let datum = OSChartDatum(label: "Q1", value: 12.5)
        XCTAssertEqual(datum.label, "Q1")
        XCTAssertEqual(datum.value, 12.5)
    }
}

@MainActor
final class ChartUITests: XCTestCase {
    func testChartBuildsView() {
        let chart = OSChart.barChart([
            OSChartDatum(label: "A", value: 1),
            OSChartDatum(label: "B", value: 2),
        ])
        XCTAssertNotNil(chart)
    }
}
