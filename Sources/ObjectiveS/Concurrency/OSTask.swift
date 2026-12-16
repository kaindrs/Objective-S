import Foundation

/// A cancellable handle to work started by `OSTask`.
@objc(OSTaskHandle)
public final class OSTaskHandle: NSObject, @unchecked Sendable {
    private let lock = NSLock()
    private var _cancelled = false
    private let task: Task<Void, Never>

    init(task: Task<Void, Never>) {
        self.task = task
        super.init()
    }

    /// Requests cancellation of the underlying Swift `Task`.
    @objc public func cancel() {
        lock.lock()
        if _cancelled {
            lock.unlock()
            return
        }
        _cancelled = true
        lock.unlock()
        task.cancel()
    }

    /// Whether cancellation has been requested.
    @objc public var isCancelled: Bool {
        lock.lock()
        defer { lock.unlock() }
        return _cancelled || task.isCancelled
    }
}

/// The Objective-C face of Swift concurrency (`Task`).
///
/// Swift's `async`/`await` cannot be called from Objective-C. `OSTask` adapts
/// asynchronous work into completion blocks while keeping structured
/// cancellation available through `OSTaskHandle`.
@objc(OSTask)
public final class OSTask: NSObject {
    private override init() {
        super.init()
    }

    /// Runs `work` on a background Swift task.
    @objc(run:)
    public static func run(_ work: @escaping @Sendable () -> Void) -> OSTaskHandle {
        let task = Task.detached {
            work()
        }
        return OSTaskHandle(task: task)
    }

    /// Runs `work` off the main actor and delivers its `OSResult` on the main actor.
    @objc(asyncWork:completion:)
    public static func async(
        _ work: @escaping @Sendable () -> OSResult,
        completion: @escaping @Sendable (OSResult) -> Void
    ) -> OSTaskHandle {
        let task = Task.detached {
            if Task.isCancelled {
                let cancelled = OSResult.failure(message: "Task was cancelled")
                await MainActor.run {
                    completion(cancelled)
                }
                return
            }
            let result = work()
            await MainActor.run {
                completion(result)
            }
        }
        return OSTaskHandle(task: task)
    }

    /// Runs `work` on the main actor.
    @objc(main:)
    public static func main(_ work: @escaping @Sendable () -> Void) -> OSTaskHandle {
        let task = Task { @MainActor in
            work()
        }
        return OSTaskHandle(task: task)
    }

    /// Suspends for `seconds` and then invokes `completion` on the main actor.
    @objc(sleep:completion:)
    public static func sleep(
        seconds: TimeInterval,
        completion: @escaping @Sendable () -> Void
    ) -> OSTaskHandle {
        let nanoseconds = UInt64(max(0, seconds) * 1_000_000_000)
        let task = Task {
            try? await Task.sleep(nanoseconds: nanoseconds)
            if Task.isCancelled {
                return
            }
            await MainActor.run {
                completion()
            }
        }
        return OSTaskHandle(task: task)
    }
}
