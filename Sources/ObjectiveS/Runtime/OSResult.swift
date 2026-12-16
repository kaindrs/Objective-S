import Foundation

/// An Objective-C-friendly result box for values that may fail.
///
/// Objective-C has no generic `Result` and no typed throws. `OSResult` carries
/// either a value or an `NSError` and can cross isolation boundaries safely.
@objc(OSResult)
public final class OSResult: NSObject, @unchecked Sendable {
    /// Whether the operation succeeded.
    @objc public let isSuccess: Bool

    /// The value produced on success, or `nil` on failure.
    @objc public let value: Any?

    /// The error produced on failure, or `nil` on success.
    @objc public let error: NSError?

    private init(value: Any?, error: NSError?) {
        self.isSuccess = error == nil
        self.value = value
        self.error = error
        super.init()
    }

    /// Creates a successful result carrying `value`.
    @objc(resultWithSuccess:)
    public static func success(_ value: Any) -> OSResult {
        OSResult(value: value, error: nil)
    }

    /// Creates a failed result carrying `error`.
    @objc(resultWithFailure:)
    public static func failure(_ error: NSError) -> OSResult {
        OSResult(value: nil, error: error)
    }

    /// Creates a failed result with a message in the `ObjectiveS.OSResult` domain.
    @objc(resultWithFailureMessage:)
    public static func failure(message: String) -> OSResult {
        let error = NSError(
            domain: "ObjectiveS.OSResult",
            code: -1,
            userInfo: [NSLocalizedDescriptionKey: message]
        )
        return OSResult(value: nil, error: error)
    }

    /// Returns the wrapped value on success, or `fallback` on failure.
    @objc public func valueOr(_ fallback: Any) -> Any {
        isSuccess ? (value ?? fallback) : fallback
    }
}
