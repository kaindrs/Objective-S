import SwiftUI

/// A SwiftUI `Button` node driven by an Objective-C block.
@objc(OSButton)
public final class OSButton: OSView {
    /// The button title.
    @objc public let title: String

    private init(title: String, systemImage: String?, action: @escaping @Sendable () -> Void) {
        self.title = title
        super.init(render: {
            AnyView(
                Group {
                    if let systemImage {
                        Button {
                            action()
                        } label: {
                            OSButtonLabel(title: title, systemImage: systemImage)
                        }
                    } else {
                        Button(title) {
                            action()
                        }
                    }
                }
            )
        })
    }

    /// Creates a titled button.
    @objc(button:action:)
    public static func button(_ title: String, action: @escaping @Sendable () -> Void) -> OSButton {
        OSButton(title: title, systemImage: nil, action: action)
    }

    /// Creates a titled button with a system image.
    @objc(button:systemImage:action:)
    public static func button(
        _ title: String,
        systemImage: String,
        action: @escaping @Sendable () -> Void
    ) -> OSButton {
        OSButton(title: title, systemImage: systemImage, action: action)
    }
}


/// `Label` requires macOS 11 / iOS 14; fall back to plain text on older systems.
private struct OSButtonLabel: View {
    let title: String
    let systemImage: String

    var body: some View {
        if #available(macOS 11.0, iOS 14.0, *) {
            Label(title, systemImage: systemImage)
        } else {
            Text(title)
        }
    }
}
