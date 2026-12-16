import SwiftUI

/// A vertical or horizontal SwiftUI `VStack`/`HStack` node.
@objc(OSStack)
public final class OSStack: OSView {
    /// The child views, in order.
    @objc public let children: [OSView]

    /// The spacing between children.
    @objc public let spacing: Double

    private init(children: [OSView], spacing: Double, isVertical: Bool) {
        self.children = children
        self.spacing = spacing
        super.init(render: {
            AnyView(
                Group {
                    if isVertical {
                        VStack(spacing: spacing) {
                            ForEach(Array(children.enumerated()), id: \.offset) { _, child in
                                child.render()
                            }
                        }
                    } else {
                        HStack(spacing: spacing) {
                            ForEach(Array(children.enumerated()), id: \.offset) { _, child in
                                child.render()
                            }
                        }
                    }
                }
            )
        })
    }

    /// Creates a vertical stack with default spacing (8 points).
    @objc(vertical:)
    public static func vertical(_ views: [OSView]) -> OSStack {
        OSStack(children: views, spacing: 8, isVertical: true)
    }

    /// Creates a vertical stack with explicit spacing.
    @objc(vertical:spacing:)
    public static func vertical(_ views: [OSView], spacing: Double) -> OSStack {
        OSStack(children: views, spacing: spacing, isVertical: true)
    }

    /// Creates a horizontal stack with default spacing (8 points).
    @objc(horizontal:)
    public static func horizontal(_ views: [OSView]) -> OSStack {
        OSStack(children: views, spacing: 8, isVertical: false)
    }

    /// Creates a horizontal stack with explicit spacing.
    @objc(horizontal:spacing:)
    public static func horizontal(_ views: [OSView], spacing: Double) -> OSStack {
        OSStack(children: views, spacing: spacing, isVertical: false)
    }
}
