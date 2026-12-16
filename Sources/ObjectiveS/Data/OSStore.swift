import Foundation
import SwiftData

/// The SwiftData model backing `OSStore`.
@available(macOS 14.0, iOS 17.0, *)
@Model
final class OSRecord {
    @Attribute(.unique) var identifier: String
    var payload: Data

    init(identifier: String, payload: Data) {
        self.identifier = identifier
        self.payload = payload
    }
}

/// The Objective-C face of a SwiftData `ModelContainer`.
///
/// SwiftData models and `ModelContext` are Swift-only. `OSStore` owns an
/// in-memory SwiftData container with a single `OSRecord` entity and exposes
/// synchronous, identifier-keyed persistence to Objective-C.
@available(macOS 14.0, iOS 17.0, *)
@objc(OSStore)
@MainActor
public final class OSStore: NSObject {
    private let container: ModelContainer
    private let context: ModelContext

    private init(container: ModelContainer) {
        self.container = container
        self.context = ModelContext(container)
        super.init()
    }

    /// Opens a new in-memory SwiftData store.
    @objc public static func openInMemory() throws -> OSStore {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: OSRecord.self, configurations: configuration)
        return OSStore(container: container)
    }

    /// Inserts or updates the record for `identifier`.
    @objc public func save(identifier: String, payload: Data) throws {
        let descriptor = FetchDescriptor<OSRecord>(
            predicate: #Predicate { $0.identifier == identifier }
        )
        if let existing = try context.fetch(descriptor).first {
            existing.payload = payload
        } else {
            context.insert(OSRecord(identifier: identifier, payload: payload))
        }
        try context.save()
    }

    /// Returns the payload for `identifier`, or throws an `OSStoreError` when absent.
    @objc public func payload(forIdentifier identifier: String) throws -> Data {
        let descriptor = FetchDescriptor<OSRecord>(
            predicate: #Predicate { $0.identifier == identifier }
        )
        guard let payload = try context.fetch(descriptor).first?.payload else {
            throw NSError(
                domain: "ObjectiveS.OSStore",
                code: 404,
                userInfo: [NSLocalizedDescriptionKey: "No record for identifier \(identifier)"]
            )
        }
        return payload
    }

    /// Returns every stored identifier, sorted ascending.
    @objc public func allIdentifiers() throws -> [String] {
        let descriptor = FetchDescriptor<OSRecord>(
            sortBy: [SortDescriptor(\.identifier)]
        )
        return try context.fetch(descriptor).map(\.identifier)
    }

    /// Removes the record for `identifier`, if present.
    @objc public func remove(identifier: String) throws {
        let descriptor = FetchDescriptor<OSRecord>(
            predicate: #Predicate { $0.identifier == identifier }
        )
        for record in try context.fetch(descriptor) {
            context.delete(record)
        }
        try context.save()
    }

    /// Removes every record.
    @objc public func removeAll() throws {
        for record in try context.fetch(FetchDescriptor<OSRecord>()) {
            context.delete(record)
        }
        try context.save()
    }
}
