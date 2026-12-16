import SwiftUI

/// A SwiftUI `Text` node.
@objc(OSText)
public final class OSText: OSView {
    /// The text content.
    @objc public let string: String

    /// Creates a text view with `string`.
    public init(_ string: String) {
        self.string = string
        super.init(render: { AnyView(Text(string)) })
    }

    /// Creates a text view with `string`.
    @objc(text:)
    public static func text(_ string: String) -> OSText {
        OSText(string)
    }

    /// Returns a bold variant of this text view.
    @objc(bold)
    public func bold() -> OSView {
        let value = string
        return OSView(render: { AnyView(Text(value).bold()) })
    }

    /// Returns a variant of this text view with the given point size.
    @objc(fontWithSize:)
    public func font(size: Double) -> OSView {
        let value = string
        return OSView(render: {
            AnyView(Text(value).font(.system(size: size)))
        })
    }
}
