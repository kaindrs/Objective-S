# Objective-S 0.2.0 — Objective-C API reference

Import once per Objective-C translation unit:

```objc
@import ObjectiveS;
```

Selectors below are the generated Objective-C selectors from
`ObjectiveS-Swift.h` and are verified by `Tests/ObjCConsumerTests`.

The module supports macOS 10.15 / iOS 15 and newer. Availability-gated APIs:
`OSProduct` (macOS 12+), `OSChart.barChart:` (macOS 13+), and `OSStore`
(macOS 14+ / iOS 17+).

## Runtime

### `OSVersion`

| Selector | Description |
| --- | --- |
| `+ (NSString *)string` | Semantic version (`"0.2.0"`). |

### `OSResult`

| Selector | Description |
| --- | --- |
| `@property (readonly) BOOL isSuccess` | `YES` when no error is present. |
| `@property (readonly) id value` | Success value, or `nil`. |
| `@property (readonly) NSError *error` | Failure error, or `nil`. |
| `+ (OSResult *)resultWithSuccess:(id)value` | Successful result. |
| `+ (OSResult *)resultWithFailure:(NSError *)error` | Failed result. |
| `+ (OSResult *)resultWithFailureMessage:(NSString *)message` | Failure in domain `ObjectiveS.OSResult`, code `-1`. |
| `- (id)valueOr:(id)fallback` | Returns `value` on success, otherwise `fallback`. |

### `OSOption`

| Selector | Description |
| --- | --- |
| `@property (readonly) BOOL isSome` | Whether a value is wrapped. |
| `@property (readonly) id value` | Wrapped value, or `nil`. |
| `+ (OSOption *)optionWithValue:(id)value` | Wraps a value. |
| `+ (OSOption *)none` | Empty option. |
| `- (void)ifSome:(void (^)(id))body` | Calls `body` when a value is present. |
| `- (OSOption *)map:(id (^)(id))transform` | Maps the wrapped value when present. |

## Concurrency

### `OSTask`

| Selector | Description |
| --- | --- |
| `+ (OSTaskHandle *)run:(void (^)(void))work` | Runs `work` on a background Swift `Task`. |
| `+ (OSTaskHandle *)asyncWork:(OSResult *(^)(void))work completion:(void (^)(OSResult *))completion` | Runs `work` off the main actor; delivers `completion` on the main actor. |
| `+ (OSTaskHandle *)main:(void (^)(void))work` | Runs `work` on the main actor. |
| `+ (OSTaskHandle *)sleep:(NSTimeInterval)seconds completion:(void (^)(void))completion` | Sleeps, then delivers `completion` on the main actor; cancelled tasks do not complete. |

### `OSTaskHandle`

| Selector | Description |
| --- | --- |
| `- (void)cancel` | Cancels the task. Idempotent. |
| `@property (readonly) BOOL isCancelled` | Whether cancellation was requested. |

## UI (ObjCUI)

### `OSView`

| Selector | Description |
| --- | --- |
| `+ (OSView *)empty` | Empty SwiftUI view node. |
| `- (OSView *)padding:(double)length` | Adds padding. |
| `- (OSView *)frameWithWidth:(double)width height:(double)height` | Fixed size. |
| `- (OSView *)opacity:(double)opacity` | Opacity multiplier. |
| `- (OSView *)foregroundColor:(OSColor *)color` | Foreground style. |
| `- (OSView *)background:(OSColor *)color` | Background color. |

### `OSText` : `OSView`

| Selector | Description |
| --- | --- |
| `@property (readonly) NSString *string` | Text content. |
| `+ (OSText *)text:(NSString *)string` | Creates a text node. |
| `- (OSView *)bold` | Bold variant. |
| `- (OSView *)fontWithSize:(double)size` | System font at point size. |

### `OSStack` : `OSView`

| Selector | Description |
| --- | --- |
| `@property (readonly) NSArray<OSView *> *children` | Child nodes. |
| `@property (readonly) double spacing` | Spacing between children. |
| `+ (OSStack *)vertical:(NSArray<OSView *> *)views` | Vertical stack, spacing `8`. |
| `+ (OSStack *)vertical:(NSArray<OSView *> *)views spacing:(double)spacing` | Vertical stack. |
| `+ (OSStack *)horizontal:(NSArray<OSView *> *)views` | Horizontal stack, spacing `8`. |
| `+ (OSStack *)horizontal:(NSArray<OSView *> *)views spacing:(double)spacing` | Horizontal stack. |

### `OSButton` : `OSView`

| Selector | Description |
| --- | --- |
| `@property (readonly) NSString *title` | Button title. |
| `+ (OSButton *)button:(NSString *)title action:(void (^)(void))action` | Titled button. |
| `+ (OSButton *)button:(NSString *)title systemImage:(NSString *)systemImage action:(void (^)(void))action` | Titled button with SF Symbol. |

### `OSColor`

| Selector | Description |
| --- | --- |
| `+ (OSColor *)colorWithRed:(double)red green:(double)green blue:(double)blue alpha:(double)alpha` | sRGB color, components in `0...1`. |
| `+ (OSColor *)label` | Primary label color. |
| `+ (OSColor *)secondaryLabel` | Secondary label color. |
| `+ (OSColor *)accent` | Accent color. |
| `+ (OSColor *)red` / `green` / `blue` | Named colors. |

### `OSState`

| Selector | Description |
| --- | --- |
| `+ (OSState *)stateWithValue:(id)value` | Creates state with an initial value. |
| `@property (copy) NSString *stringValue` | String value. |
| `@property BOOL boolValue` | Boolean value. |
| `@property NSInteger intValue` | Integer value. |
| `- (OSSubscription *)onChange:(void (^)(id))handler` | Calls `handler` on every change; cancel the subscription to stop. |

### `OSTextField` : `OSView`

| Selector | Description |
| --- | --- |
| `+ (OSTextField *)textFieldWithState:(OSState *)state placeholder:(NSString *)placeholder` | Text field without a label. |
| `+ (OSTextField *)textFieldWithLabel:(NSString *)label state:(OSState *)state placeholder:(NSString *)placeholder` | Text field with a label. |
| `+ (OSTextField *)secureTextFieldWithState:(OSState *)state placeholder:(NSString *)placeholder` | Secure field without a label. |
| `+ (OSTextField *)secureTextFieldWithLabel:(NSString *)label state:(OSState *)state placeholder:(NSString *)placeholder` | Secure field with a label. |

### `OSToggle` : `OSView`

| Selector | Description |
| --- | --- |
| `+ (OSToggle *)toggleWithLabel:(NSString *)label state:(OSState *)state` | Labelled toggle backed by a boolean `OSState`. |

### `OSPicker` : `OSView`

| Selector | Description |
| --- | --- |
| `+ (OSPicker *)pickerWithLabel:(NSString *)label options:(NSArray<NSString *> *)options selection:(OSState *)state` | Labelled picker; selection is the selected index (`intValue`). |

### `OSHost`

| Selector | Description |
| --- | --- |
| `- (instancetype)initWithRootView:(OSView *)rootView` | Hosts an `OSView` tree. Subclass of `UIViewController` on iOS and `NSViewController` on macOS. |

`OSHost` is `@MainActor`; load and present it on the main thread.

## Observe

### `OSPublisher`

| Selector | Description |
| --- | --- |
| `- (void)send:(id)value` | Sends a value to current subscribers synchronously. |
| `- (OSSubscription *)sink:(void (^)(id))receive` | Subscribes a block; returns a cancellable subscription. |

### `OSObservable`

| Selector | Description |
| --- | --- |
| `- (instancetype)init:(id)value` | Creates an observable with an initial value. |
| `@property (readwrite) id value` | Current value; setting notifies observers. |
| `- (OSSubscription *)observe:(void (^)(id))handler` | Delivers the current value immediately, then every change. |

### `OSSubscription`

| Selector | Description |
| --- | --- |
| `- (void)cancel` | Cancels the subscription. Idempotent. |
| `@property (readonly) BOOL isCancelled` | Whether cancelled. |

## Data

### `OSJSON`

| Selector | Description |
| --- | --- |
| `+ (OSResult *)dataWithObject:(id)object` | Encodes a JSON-compatible object graph to UTF-8 `NSData` (sorted keys). |
| `+ (OSResult *)stringWithObject:(id)object` | Encodes to a JSON `NSString`. |
| `+ (OSResult *)objectWithData:(NSData *)data` | Decodes JSON data to Foundation objects. |
| `+ (OSResult *)objectWithJSONString:(NSString *)string` | Decodes a JSON string. |

Unsupported top-level types (e.g. `NSDate`) return a failed `OSResult` rather
than raising.

### `OSStore`

| Selector | Description |
| --- | --- |
| `+ (nullable OSStore *)openInMemoryAndReturnError:(NSError **)error` | Opens an in-memory SwiftData container. |
| `- (BOOL)saveWithIdentifier:(NSString *)identifier payload:(NSData *)payload error:(NSError **)error` | Upserts a record. |
| `- (nullable NSData *)payloadForIdentifier:(NSString *)identifier error:(NSError **)error` | Returns payload; error code `404` in domain `ObjectiveS.OSStore` when absent. |
| `- (nullable NSArray<NSString *> *)allIdentifiersAndReturnError:(NSError **)error` | Sorted identifiers. |
| `- (BOOL)removeWithIdentifier:(NSString *)identifier error:(NSError **)error` | Deletes one record. |
| `- (BOOL)removeAllAndReturnError:(NSError **)error` | Deletes all records. |

`OSStore` is `@MainActor`; call it on the main thread.

## Kit

### `OSProduct`

| Selector | Description |
| --- | --- |
| `@property (readonly) NSString *identifier` | Product identifier. |
| `@property (readonly) NSString *displayName` | Localized name. |
| `@property (readonly) NSString *productDescription` | Localized description. |
| `@property (readonly) NSString *displayPrice` | Localized price string. |
| `+ (OSTaskHandle *)fetch:(NSArray<NSString *> *)identifiers completion:(void (^)(NSArray<OSProduct *> * _Nullable, NSError * _Nullable))completion` | StoreKit 2 product fetch; completion on the main actor. |

### `OSChartDatum`

| Selector | Description |
| --- | --- |
| `@property (readonly) NSString *label` | Category label. |
| `@property (readonly) double value` | Numeric value. |
| `- (instancetype)initWithLabel:(NSString *)label value:(double)value` | Creates a datum. |
| `+ (OSChartDatum *)datumWithLabel:(NSString *)label value:(double)value` | Creates a datum. |

### `OSChartSeries`

| Selector | Description |
| --- | --- |
| `@property (readonly) NSString *name` | Series name. |
| `@property (readonly) NSArray<NSNumber *> *values` | Values in chronological order. |
| `@property (readonly) OSColor *color` | Optional series color. |
| `+ (OSChartSeries *)seriesWithName:(NSString *)name values:(NSArray<NSNumber *> *)values` | Creates a series with palette color. |
| `+ (OSChartSeries *)seriesWithName:(NSString *)name values:(NSArray<NSNumber *> *)values color:(OSColor *)color` | Creates a colored series. |

### `OSChart` : `OSView`

| Selector | Description |
| --- | --- |
| `+ (OSChart *)barChart:(NSArray<OSChartDatum *> *)data` | Swift Charts bar chart node (macOS 13+). |
| `+ (OSChart *)stackedAreaChart:(NSArray<OSChartSeries *> *)series valueLabel:(NSString *)valueLabel` | Stacked area chart, one sample per second, X axis counts back from `now` (`-45s … now`), Y axis labelled with `valueLabel` (macOS 13+). |
| `+ (OSChart *)stackedAreaChart:(NSArray<OSChartSeries *> *)series valueLabel:(NSString *)valueLabel interval:(double)interval` | Same with an explicit sample interval in seconds. |
