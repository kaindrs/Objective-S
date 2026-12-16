import Foundation
import SwiftUI

/// An Objective-C-constructible SwiftUI view tree.
///
/// `OSView` is the base node of the ObjCUI tree. Instances are immutable
/// descriptions; `OSHost` turns a tree into a real SwiftUI hosting controller.
@objc(OSView)
open class OSView: NSObject {
    let render: () -> AnyView

    init(render: @escaping () -> AnyView) {
        self.render = render
        super.init()
    }

    /// An empty view.
    @objc public static func empty() -> OSView {
        OSView(render: { AnyView(EmptyView()) })
    }

    /// Adds padding around the view.
    @objc public func padding(_ length: Double) -> OSView {
        let base = render
        return OSView(render: { AnyView(base().padding(length)) })
    }

    /// Constrains the view to a fixed width and height.
    @objc public func frame(width: Double, height: Double) -> OSView {
        let base = render
        return OSView(render: {
            AnyView(base().frame(width: width, height: height))
        })
    }

    /// Applies an opacity multiplier.
    @objc public func opacity(_ opacity: Double) -> OSView {
        let base = render
        return OSView(render: { AnyView(base().opacity(opacity)) })
    }

    /// Applies a foreground color.
    @objc public func foregroundColor(_ color: OSColor) -> OSView {
        let base = render
        return OSView(render: {
            AnyView(base().foregroundColor(color.color))
        })
    }

    /// Applies a background color.
    @objc public func background(_ color: OSColor) -> OSView {
        let base = render
        return OSView(render: {
            AnyView(base().background(color.color))
        })
    }
}

/// An Objective-C wrapper around SwiftUI's `Color`.
@objc(OSColor)
public final class OSColor: NSObject, @unchecked Sendable {
    let color: Color

    init(color: Color) {
        self.color = color
        super.init()
    }

    /// Creates a color from sRGB components in `0...1`.
    @objc(colorWithRed:green:blue:alpha:)
    public static func color(red: Double, green: Double, blue: Double, alpha: Double) -> OSColor {
        OSColor(color: Color(red: red, green: green, blue: blue, opacity: alpha))
    }

    /// The system's primary label color.
    @objc public static var label: OSColor { OSColor(color: .primary) }
    /// The system's secondary label color.
    @objc public static var secondaryLabel: OSColor { OSColor(color: .secondary) }
    /// The system accent color.
    @objc public static var accent: OSColor { OSColor(color: .accentColor) }
    /// Pure red.
    @objc public static var red: OSColor { OSColor(color: .red) }
    /// Pure green.
    @objc public static var green: OSColor { OSColor(color: .green) }
    /// Pure blue.
    @objc public static var blue: OSColor { OSColor(color: .blue) }
}
