import Foundation

/// Objective-S (OS) is the Objective-C layer for the post-Swift Apple SDK.
///
/// Every type in this module is exposed to Objective-C with the `OS` prefix.
/// Foundation (`NS`) stays the substrate; Objective-S (`OS`) is the bridge to
/// SwiftUI, SwiftData, Combine, StoreKit 2, Swift Charts, and Swift concurrency.
@objc(OSVersion)
public final class OSVersion: NSObject {
    /// Semantic version of the Objective-S bridge.
    @objc public static let string = "0.1.0"

    /// The inception date of the Objective-S project, carried forward from the
    /// original `bleen-dev/Objective-S` repository (2016-09-09T21:30:12Z).
    @objc public static let inceptionDate = "2016-09-09T21:30:12Z"

    private override init() {
        super.init()
    }
}
