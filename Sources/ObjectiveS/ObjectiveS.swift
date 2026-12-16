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

    private override init() {
        super.init()
    }
}
