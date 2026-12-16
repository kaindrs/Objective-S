import Foundation
import StoreKit

/// The Objective-C face of a StoreKit 2 `Product`.
@available(macOS 12.0, iOS 15.0, *)
@objc(OSProduct)
public final class OSProduct: NSObject, @unchecked Sendable {
    /// The product identifier.
    @objc public let identifier: String
    /// The localized display name.
    @objc public let displayName: String
    /// The localized product description.
    @objc public let productDescription: String
    /// The localized, formatted price.
    @objc public let displayPrice: String

    init(_ product: Product) {
        self.identifier = product.id
        self.displayName = product.displayName
        self.productDescription = product.description
        self.displayPrice = product.displayPrice
        super.init()
    }

    /// Fetches StoreKit 2 products. `completion` is delivered on the main actor.
    @objc(fetch:completion:)
    public static func fetch(
        _ identifiers: [String],
        completion: @escaping @Sendable ([OSProduct]?, NSError?) -> Void
    ) -> OSTaskHandle {
        let task = Task {
            do {
                let products = try await Product.products(for: identifiers)
                let wrapped = products.map(OSProduct.init)
                await MainActor.run {
                    completion(wrapped, nil)
                }
            } catch {
                await MainActor.run {
                    completion(nil, error as NSError)
                }
            }
        }
        return OSTaskHandle(task: task)
    }
}
