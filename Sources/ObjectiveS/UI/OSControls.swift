import Foundation
import SwiftUI
@preconcurrency import Combine

/// A mutable value backing Objective-SUI controls.
///
/// Controls such as `OSTextField`, `OSToggle` and `OSPicker` read and write an
/// `OSState`, so they stay in sync with each other and with Objective-C.
@objc(OSState)
public final class OSState: NSObject, ObservableObject, @unchecked Sendable {
    @Published var value: Any

    /// Creates state with an initial value.
    @objc public init(_ value: Any) {
        self.value = value
        super.init()
    }

    /// Creates state with an initial value.
    @objc(stateWithValue:)
    public static func state(_ value: Any) -> OSState {
        OSState(value)
    }

    /// The value as a string (empty string for nil/non-string values).
    @objc public var stringValue: String {
        get { value as? String ?? "" }
        set { value = newValue }
    }

    /// The value as a boolean (false for nil/non-boolean values).
    @objc public var boolValue: Bool {
        get { value as? Bool ?? false }
        set { value = newValue }
    }

    /// The value as an integer (0 for nil/non-integer values).
    @objc public var intValue: Int {
        get { value as? Int ?? 0 }
        set { value = newValue }
    }

    /// Calls `handler` whenever the value changes. Cancel the returned
    /// subscription to stop receiving updates.
    @objc public func onChange(_ handler: @escaping (Any) -> Void) -> OSSubscription {
        let cancellable = $value.dropFirst().sink { value in
            handler(value)
        }
        return OSSubscription {
            cancellable.cancel()
        }
    }
}

private struct OSTextFieldView: View {
    @ObservedObject var state: OSState
    let label: String
    let placeholder: String
    let secure: Bool

    var body: some View {
        if label.isEmpty {
            field
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.callout)
                    .foregroundColor(.secondary)
                field
            }
        }
    }

    @ViewBuilder
    private var field: some View {
        if secure {
            SecureField(placeholder, text: binding)
        } else {
            TextField(placeholder, text: binding)
        }
    }

    private var binding: Binding<String> {
        Binding(
            get: { state.stringValue },
            set: { state.stringValue = $0 }
        )
    }
}

/// A SwiftUI text field backed by an `OSState` string.
@objc(OSTextField)
public final class OSTextField: OSView {
    private init(label: String, placeholder: String, state: OSState, secure: Bool) {
        super.init(render: {
            AnyView(OSTextFieldView(state: state, label: label, placeholder: placeholder, secure: secure))
        })
    }

    /// Creates a text field without a label.
    @objc(textFieldWithState:placeholder:)
    public static func textField(state: OSState, placeholder: String) -> OSTextField {
        OSTextField(label: "", placeholder: placeholder, state: state, secure: false)
    }

    /// Creates a text field with a label above it.
    @objc(textFieldWithLabel:state:placeholder:)
    public static func textField(label: String, state: OSState, placeholder: String) -> OSTextField {
        OSTextField(label: label, placeholder: placeholder, state: state, secure: false)
    }

    /// Creates a secure (masked) text field without a label.
    @objc(secureTextFieldWithState:placeholder:)
    public static func secureTextField(state: OSState, placeholder: String) -> OSTextField {
        OSTextField(label: "", placeholder: placeholder, state: state, secure: true)
    }

    /// Creates a secure (masked) text field with a label above it.
    @objc(secureTextFieldWithLabel:state:placeholder:)
    public static func secureTextField(label: String, state: OSState, placeholder: String) -> OSTextField {
        OSTextField(label: label, placeholder: placeholder, state: state, secure: true)
    }
}

private struct OSToggleView: View {
    @ObservedObject var state: OSState
    let label: String

    var body: some View {
        Toggle(label, isOn: Binding(
            get: { state.boolValue },
            set: { state.boolValue = $0 }
        ))
    }
}

/// A SwiftUI toggle backed by an `OSState` boolean.
@objc(OSToggle)
public final class OSToggle: OSView {
    private init(label: String, state: OSState) {
        super.init(render: {
            AnyView(OSToggleView(state: state, label: label))
        })
    }

    /// Creates a labelled toggle.
    @objc(toggleWithLabel:state:)
    public static func toggle(label: String, state: OSState) -> OSToggle {
        OSToggle(label: label, state: state)
    }
}

private struct OSPickerView: View {
    @ObservedObject var state: OSState
    let label: String
    let options: [String]

    var body: some View {
        Picker(label, selection: Binding(
            get: { state.intValue },
            set: { state.intValue = $0 }
        )) {
            ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                Text(option).tag(index)
            }
        }
    }
}

/// A SwiftUI picker backed by an `OSState` index into an options array.
@objc(OSPicker)
public final class OSPicker: OSView {
    private init(label: String, options: [String], selection: OSState) {
        super.init(render: {
            AnyView(OSPickerView(state: selection, label: label, options: options))
        })
    }

    /// Creates a labelled picker whose selection is the selected index.
    @objc(pickerWithLabel:options:selection:)
    public static func picker(label: String, options: [String], selection: OSState) -> OSPicker {
        OSPicker(label: label, options: options, selection: selection)
    }
}
