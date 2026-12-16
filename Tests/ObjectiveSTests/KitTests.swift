import XCTest
@testable import ObjectiveS

@available(macOS 14.0, iOS 17.0, *)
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

    func testChartSeries() {
        let series = OSChartSeries.series("Download", values: [1, 2, 3])
        XCTAssertEqual(series.name, "Download")
        XCTAssertEqual(series.values, [1, 2, 3])
        XCTAssertNil(series.color)
        let colored = OSChartSeries.series("Upload", values: [0.5, 1.5], color: .blue)
        XCTAssertEqual(colored.values, [0.5, 1.5])
        XCTAssertNotNil(colored.color)
        let chart = OSChart.stackedAreaChart([series, colored], valueLabel: "KB/s")
        XCTAssertNotNil(chart)
        let intervalChart = OSChart.stackedAreaChart([series], valueLabel: "KB/s", interval: 2.0)
        XCTAssertNotNil(intervalChart)
    }
}

@available(macOS 14.0, iOS 17.0, *)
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
