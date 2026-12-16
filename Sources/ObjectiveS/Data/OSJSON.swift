import Foundation

/// Modern Foundation JSON bridging with `OSResult` semantics.
///
/// Every method returns an `OSResult` instead of using `NSError**`, so it is
/// safe to chain and to pass across concurrency boundaries.
@objc(OSJSON)
public final class OSJSON: NSObject {
    private override init() {
        super.init()
    }

    /// Encodes a JSON-compatible object graph (dictionary, array, string,
    /// number, `NSNull`) into UTF-8 JSON data.
    @objc(dataWithObject:)
    public static func data(withObject object: Any) -> OSResult {
        guard JSONSerialization.isValidJSONObject(object) else {
            return OSResult.failure(message: "Object is not JSON-compatible")
        }
        do {
            let data = try JSONSerialization.data(
                withJSONObject: object,
                options: [.sortedKeys, .withoutEscapingSlashes]
            )
            return OSResult.success(data)
        } catch {
            return OSResult.failure(error as NSError)
        }
    }

    /// Encodes a JSON-compatible object graph into a JSON string.
    @objc(stringWithObject:)
    public static func string(from object: Any) -> OSResult {
        let dataResult = data(withObject: object)
        guard dataResult.isSuccess, let data = dataResult.value as? Data else {
            return dataResult
        }
        guard let string = String(data: data, encoding: .utf8) else {
            return OSResult.failure(message: "Encoded JSON is not valid UTF-8")
        }
        return OSResult.success(string)
    }

    /// Decodes UTF-8 JSON data into Foundation objects.
    @objc(objectWithData:)
    public static func object(from data: Data) -> OSResult {
        do {
            let object = try JSONSerialization.jsonObject(
                with: data,
                options: [.fragmentsAllowed]
            )
            return OSResult.success(object)
        } catch {
            return OSResult.failure(error as NSError)
        }
    }

    /// Decodes a JSON string into Foundation objects.
    @objc(objectWithJSONString:)
    public static func object(fromJSON string: String) -> OSResult {
        guard let data = string.data(using: .utf8) else {
            return OSResult.failure(message: "Input is not valid UTF-8")
        }
        return object(from: data)
    }
}
