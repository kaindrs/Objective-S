import XCTest
import AppKit
import SwiftUI
@testable import ObjectiveS

@available(macOS 14.0, iOS 17.0, *)
@MainActor
final class FormControlsTests: XCTestCase {
    func testStateAccessorsAndObserver() {
        let state = OSState("hello")
        XCTAssertEqual(state.stringValue, "hello")
        var seen: [String] = []
        let subscription = state.onChange { value in
            seen.append(value as? String ?? "")
        }
        state.stringValue = "world"
        XCTAssertEqual(state.stringValue, "world")
        XCTAssertEqual(seen, ["world"])
        subscription.cancel()
        state.stringValue = "ignored"
        XCTAssertEqual(seen, ["world"])

        let flag = OSState(false)
        XCTAssertFalse(flag.boolValue)
        flag.boolValue = true
        XCTAssertTrue(flag.boolValue)

        let index = OSState(1)
        XCTAssertEqual(index.intValue, 1)
        index.intValue = 2
        XCTAssertEqual(index.intValue, 2)
    }

    func testFormControlsRender() {
        let text = OSState("hello")
        let flag = OSState(false)
        let choice = OSState(1)

        let field = OSTextField.textField(label: "Name", state: text, placeholder: "Type")
        let secure = OSTextField.secureTextField(state: text, placeholder: "Key")
        let toggle = OSToggle.toggle(label: "Enabled", state: flag)
        let picker = OSPicker.picker(label: "Format", options: ["A", "B"], selection: choice)
        let root = OSStack.vertical([field, secure, toggle, picker], spacing: 8)

        let host = NSHostingView(rootView: root.render())
        host.frame = NSRect(x: 0, y: 0, width: 320, height: 200)
        host.layoutSubtreeIfNeeded()
        XCTAssertNotNil(host)

        text.stringValue = "bye"
        flag.boolValue = true
        choice.intValue = 0
        XCTAssertEqual(text.stringValue, "bye")
        XCTAssertTrue(flag.boolValue)
        XCTAssertEqual(choice.intValue, 0)
    }
}
