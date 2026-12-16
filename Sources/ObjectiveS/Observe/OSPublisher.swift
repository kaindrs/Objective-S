import Foundation
@preconcurrency import Combine

/// A cancellable subscription to an `OSPublisher` or `OSObservable`.
@objc(OSSubscription)
public final class OSSubscription: NSObject, @unchecked Sendable {
    private let lock = NSLock()
    private var _cancelled = false
    private let onCancel: () -> Void

    init(onCancel: @escaping () -> Void) {
        self.onCancel = onCancel
        super.init()
    }

    /// Cancels the subscription. Idempotent.
    @objc public func cancel() {
        lock.lock()
        if _cancelled {
            lock.unlock()
            return
        }
        _cancelled = true
        lock.unlock()
        onCancel()
    }

    /// Whether the subscription has been cancelled.
    @objc public var isCancelled: Bool {
        lock.lock()
        defer { lock.unlock() }
        return _cancelled
    }
}

/// The Objective-C face of a Combine `PassthroughSubject`.
///
/// Values sent from any thread are delivered synchronously to every active
/// `sink` block. Call `cancel` on the returned subscription to stop delivery.
@objc(OSPublisher)
public final class OSPublisher: NSObject, @unchecked Sendable {
    private let subject = PassthroughSubject<Any, Never>()

    public override init() {
        super.init()
    }

    /// Sends `value` to all current subscribers.
    @objc public func send(_ value: Any) {
        subject.send(value)
    }

    /// Subscribes a block to future values.
    @objc public func sink(_ receive: @escaping (Any) -> Void) -> OSSubscription {
        let cancellable = subject.sink { value in
            receive(value)
        }
        return OSSubscription {
            cancellable.cancel()
        }
    }
}
