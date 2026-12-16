import SwiftUI

#if canImport(UIKit)
import UIKit

/// Hosts an `OSView` tree in a SwiftUI `UIHostingController`.
@objc(OSHost)
@MainActor
public final class OSHost: UIViewController {
    private let hosting: UIHostingController<AnyView>

    /// Creates a host controller for `rootView`.
    @objc public init(rootView: OSView) {
        self.hosting = UIHostingController(rootView: rootView.render())
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        addChild(hosting)
        hosting.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hosting.view)
        NSLayoutConstraint.activate([
            hosting.view.topAnchor.constraint(equalTo: view.topAnchor),
            hosting.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            hosting.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hosting.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
        hosting.didMove(toParent: self)
    }
}

#elseif canImport(AppKit)
import AppKit

/// Hosts an `OSView` tree in a SwiftUI `NSHostingController`.
@objc(OSHost)
@MainActor
public final class OSHost: NSViewController {
    private let hosting: NSHostingController<AnyView>

    /// Creates a host controller for `rootView`.
    @objc public init(rootView: OSView) {
        self.hosting = NSHostingController(rootView: rootView.render())
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func loadView() {
        view = NSView()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        addChild(hosting)
        hosting.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hosting.view)
        NSLayoutConstraint.activate([
            hosting.view.topAnchor.constraint(equalTo: view.topAnchor),
            hosting.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            hosting.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hosting.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
    }
}
#endif
