import XCTest
import AppKit
import SwiftUI
@testable import ObjectiveS

@available(macOS 14.0, iOS 17.0, *)
@MainActor
final class UITests: XCTestCase {
    func testTextNode() {
        let text = OSText.text("Hello")
        XCTAssertEqual(text.string, "Hello")
        let styled = text.bold()
        XCTAssertNotNil(styled)
    }

    func testStackNode() {
        let text = OSText.text("Hi")
        let stack = OSStack.vertical([text], spacing: 12)
        XCTAssertEqual(stack.children.count, 1)
        XCTAssertEqual(stack.spacing, 12)
        XCTAssertTrue(stack.children.first === text)
        XCTAssertEqual(OSStack.horizontal([text]).spacing, 8)
        XCTAssertEqual(OSStack.vertical([text]).spacing, 8)
    }

    func testButtonNode() {
        let button = OSButton.button("Tap") {}
        XCTAssertEqual(button.title, "Tap")
        let iconButton = OSButton.button("Tap", systemImage: "star") {}
        XCTAssertEqual(iconButton.title, "Tap")
    }

    func testModifiersReturnViews() {
        let color = OSColor.color(red: 0.1, green: 0.2, blue: 0.3, alpha: 1)
        XCTAssertNotNil(color)
        let view = OSText.text("X")
            .padding(8)
            .frame(width: 100, height: 40)
            .opacity(0.5)
            .foregroundColor(.label)
            .background(.accent)
        XCTAssertNotNil(view)
        XCTAssertNotNil(OSView.empty())
    }

    func testHostLoadsSwiftUIHierarchy() {
        let root = OSStack.vertical([
            OSText.text("Title").font(size: 20),
            OSText.text("Subtitle").bold(),
            OSButton.button("Go") {},
            OSChart.barChart([OSChartDatum(label: "A", value: 3)]),
        ], spacing: 10)
        let host = OSHost(rootView: root)
        host.loadViewIfNeeded()
        XCTAssertNotNil(host.view)
        XCTAssertGreaterThan(host.children.count, 0)
        host.view.frame = NSRect(x: 0, y: 0, width: 320, height: 240)
        host.view.layoutSubtreeIfNeeded()
    }
}
