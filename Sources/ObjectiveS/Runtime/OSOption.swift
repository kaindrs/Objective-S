import Foundation

/// An Objective-C-friendly optional box.
///
/// `nil` already means "absence" in Objective-C, but `OSOption` models the
/// value explicitly so it can be composed, mapped, and passed through
/// Swift-facing shims without losing the distinction between "no value" and
/// "wrapped value".
@objc(OSOption)
public final class OSOption: NSObject, @unchecked Sendable {
    /// Whether the option contains a value.
    @objc public let isSome: Bool

    /// The wrapped value, or `nil` when the option is empty.
    @objc public let value: Any?

    private init(value: Any?) {
        self.isSome = value != nil
        self.value = value
        super.init()
    }

    /// Creates an option wrapping `value`.
    @objc(optionWithValue:)
    public static func some(_ value: Any) -> OSOption {
        OSOption(value: value)
    }

    /// Creates an empty option.
    @objc(none)
    public static func none() -> OSOption {
        OSOption(value: nil)
    }

    /// Invokes `body` with the wrapped value when present.
    @objc public func ifSome(_ body: (Any) -> Void) {
        if let value {
            body(value)
        }
    }

    /// Transforms the wrapped value when present.
    @objc public func map(_ transform: (Any) -> Any) -> OSOption {
        guard let value else {
            return OSOption(value: nil)
        }
        return OSOption(value: transform(value))
    }
}
