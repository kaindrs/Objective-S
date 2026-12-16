import Foundation
@preconcurrency import Combine

/// The Objective-C face of a Combine `CurrentValueSubject`.
///
/// Reading `value` returns the current value; writing it notifies every active
/// observer synchronously with the new value. `observe` immediately delivers
/// the current value and then every subsequent change.
@objc(OSObservable)
public final class OSObservable: NSObject, @unchecked Sendable {
    private let subject: CurrentValueSubject<Any, Never>

    /// Creates an observable with an initial value.
    @objc public init(_ value: Any) {
        self.subject = CurrentValueSubject(value)
        super.init()
    }

    /// The current value. Assigning a new value notifies observers.
    @objc public var value: Any {
        get {
            subject.value
        }
        set {
            subject.value = newValue
        }
    }

    /// Observes current and future values.
    @objc public func observe(_ handler: @escaping (Any) -> Void) -> OSSubscription {
        let cancellable = subject.sink { value in
            handler(value)
        }
        return OSSubscription {
            cancellable.cancel()
        }
    }
}
