#import <XCTest/XCTest.h>
@import ObjectiveS;

@interface ObjCConsumerTests : XCTestCase
@end

@implementation ObjCConsumerTests

- (void)testVersion {
    XCTAssertEqualObjects(OSVersion.string, @"0.2.0");
}

- (void)testResult {
    OSResult *ok = [OSResult resultWithSuccess:@"value"];
    XCTAssertTrue(ok.isSuccess);
    XCTAssertEqualObjects(ok.value, @"value");
    XCTAssertNil(ok.error);
    XCTAssertEqualObjects([ok valueOr:@"fallback"], @"value");

    NSError *error = [NSError errorWithDomain:@"test" code:7 userInfo:nil];
    OSResult *failed = [OSResult resultWithFailure:error];
    XCTAssertFalse(failed.isSuccess);
    XCTAssertNil(failed.value);
    XCTAssertEqualObjects(failed.error, error);
    XCTAssertEqualObjects([failed valueOr:@"fallback"], @"fallback");

    OSResult *messaged = [OSResult resultWithFailureMessage:@"boom"];
    XCTAssertEqualObjects(messaged.error.localizedDescription, @"boom");
}

- (void)testOption {
    OSOption *some = [OSOption optionWithValue:@42];
    XCTAssertTrue(some.isSome);
    XCTAssertEqualObjects(some.value, @42);
    __block id seen = nil;
    [some ifSome:^(id value) {
        seen = value;
    }];
    XCTAssertEqualObjects(seen, @42);
    XCTAssertEqualObjects([[some map:^id(id value) {
        return @([(NSNumber *)value integerValue] + 1);
    }] value], @43);

    OSOption *none = [OSOption none];
    XCTAssertFalse(none.isSome);
    XCTAssertNil(none.value);
    __block BOOL called = NO;
    [none ifSome:^(id value) {
        called = YES;
    }];
    XCTAssertFalse(called);
}

- (void)testUIViewTree {
    OSText *text = [OSText text:@"Hello"];
    XCTAssertEqualObjects(text.string, @"Hello");
    OSView *styled = [text fontWithSize:24];
    XCTAssertNotNil(styled);
    XCTAssertNotNil([text bold]);

    OSButton *button = [OSButton button:@"Tap" action:^{
    }];
    XCTAssertEqualObjects(button.title, @"Tap");

    OSStack *stack = [OSStack vertical:@[text, button] spacing:14];
    XCTAssertEqual(stack.children.count, 2);
    XCTAssertEqual(stack.spacing, 14.0);
    XCTAssertEqual(stack.children.firstObject, text);

    OSStack *horizontal = [OSStack horizontal:@[text]];
    XCTAssertEqual(horizontal.spacing, 8.0);

    OSView *decorated = [[text padding:8] frameWithWidth:200 height:44];
    XCTAssertNotNil(decorated);
    OSColor *color = [OSColor colorWithRed:0.1 green:0.2 blue:0.3 alpha:1.0];
    XCTAssertNotNil(color);
    XCTAssertNotNil([decorated background:[OSColor accent]]);
    XCTAssertNotNil([decorated foregroundColor:[OSColor label]]);
    XCTAssertNotNil([OSView empty]);

    if (@available(macOS 13.0, *)) {
        OSChartDatum *da = [OSChartDatum datumWithLabel:@"A" value:1.0];
        OSChartDatum *db = [OSChartDatum datumWithLabel:@"B" value:80.7];
        XCTAssertEqual(da.value, 1.0);
        XCTAssertEqual(db.value, 80.7);
        OSChart *chart = [OSChart barChart:@[da, db]];
        XCTAssertNotNil(chart);
        OSChartSeries *download = [OSChartSeries seriesWithName:@"Download" values:@[@7.5, @8.0, @6.5]];
        OSChartSeries *upload = [OSChartSeries seriesWithName:@"Upload" values:@[@1.9, @2.1, @1.5] color:[OSColor blue]];
        XCTAssertEqualObjects(download.name, @"Download");
        XCTAssertEqual(download.values.count, 3);
        XCTAssertEqualObjects(upload.name, @"Upload");
        OSChart *stacked = [OSChart stackedAreaChart:@[download, upload] valueLabel:@"KB/s"];
        XCTAssertNotNil(stacked);
    }

    OSHost *host = [[OSHost alloc] initWithRootView:stack];
    XCTAssertNotNil(host);
    XCTAssertNotNil(host.view);
}

- (void)testFormControls {
    OSState *state = [OSState stateWithValue:@"hello"];
    XCTAssertEqualObjects(state.stringValue, @"hello");

    __block id changed = nil;
    OSSubscription *subscription = [state onChange:^(id value) {
        changed = value;
    }];
    state.stringValue = @"bye";
    XCTAssertEqualObjects(state.stringValue, @"bye");
    XCTAssertEqualObjects(changed, @"bye");
    [subscription cancel];

    OSState *flag = [OSState stateWithValue:@NO];
    XCTAssertFalse(flag.boolValue);
    flag.boolValue = YES;
    XCTAssertTrue(flag.boolValue);

    OSState *index = [OSState stateWithValue:@1];
    XCTAssertEqual(index.intValue, 1);
    index.intValue = 2;
    XCTAssertEqual(index.intValue, 2);

    OSTextField *field = [OSTextField textFieldWithLabel:@"Name" state:state placeholder:@"Type"];
    XCTAssertNotNil(field);
    OSTextField *secureField = [OSTextField secureTextFieldWithState:state placeholder:@"Key"];
    XCTAssertNotNil(secureField);
    OSToggle *toggle = [OSToggle toggleWithLabel:@"Enabled" state:flag];
    XCTAssertNotNil(toggle);
    OSPicker *picker = [OSPicker pickerWithLabel:@"Format" options:@[@"A", @"B"] selection:index];
    XCTAssertNotNil(picker);
}

- (void)testJSON {
    OSResult *encoded = [OSJSON stringWithObject:@{@"b": @2, @"a": @1}];
    XCTAssertTrue(encoded.isSuccess);
    XCTAssertEqualObjects(encoded.value, @"{\"a\":1,\"b\":2}");

    OSResult *decoded = [OSJSON objectWithJSONString:@"{\"name\":\"Objective-S\"}"];
    XCTAssertTrue(decoded.isSuccess);
    XCTAssertEqualObjects([decoded.value objectForKey:@"name"], @"Objective-S");

    OSResult *invalid = [OSJSON objectWithJSONString:@"{nope"];
    XCTAssertFalse(invalid.isSuccess);
    XCTAssertNotNil(invalid.error);

    NSData *data = [OSJSON dataWithObject:@[@1, @2]].value;
    XCTAssertEqualObjects([[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding], @"[1,2]");
}

- (void)testPublisherAndObservable {
    OSPublisher *publisher = [OSPublisher new];
    __block NSMutableArray *received = [NSMutableArray array];
    OSSubscription *subscription = [publisher sink:^(id value) {
        [received addObject:value];
    }];
    [publisher send:@"one"];
    [publisher send:@"two"];
    XCTAssertEqualObjects(received, (@[@"one", @"two"]));
    [subscription cancel];
    XCTAssertTrue(subscription.isCancelled);
    [publisher send:@"three"];
    XCTAssertEqualObjects(received, (@[@"one", @"two"]));

    OSObservable *observable = [[OSObservable alloc] init:@0];
    XCTAssertEqualObjects(observable.value, @0);
    __block NSMutableArray *seen = [NSMutableArray array];
    OSSubscription *observation = [observable observe:^(id value) {
        [seen addObject:value];
    }];
    observable.value = @5;
    XCTAssertEqualObjects(seen, (@[@0, @5]));
    [observation cancel];
    observable.value = @9;
    XCTAssertEqualObjects(seen, (@[@0, @5]));
}

- (void)testTaskAsync {
    XCTestExpectation *expectation = [self expectationWithDescription:@"async completion"];
    __block BOOL onMain = NO;
    __block id value = nil;
    OSTaskHandle *handle = [OSTask asyncWork:^OSResult *{
        XCTAssertFalse([NSThread isMainThread]);
        return [OSResult resultWithSuccess:@"done"];
    } completion:^(OSResult *result) {
        onMain = [NSThread isMainThread];
        value = result.value;
        [expectation fulfill];
    }];
    XCTAssertFalse(handle.isCancelled);
    [self waitForExpectations:@[expectation] timeout:3.0];
    XCTAssertTrue(onMain);
    XCTAssertEqualObjects(value, @"done");
}

- (void)testTaskRunSleepCancelAndMain {
    XCTestExpectation *runExpectation = [self expectationWithDescription:@"run"];
    OSTaskHandle *runHandle = [OSTask run:^{
        [runExpectation fulfill];
    }];
    XCTAssertNotNil(runHandle);

    XCTestExpectation *mainExpectation = [self expectationWithDescription:@"main"];
    OSTaskHandle *mainHandle = [OSTask main:^{
        XCTAssertTrue([NSThread isMainThread]);
        [mainExpectation fulfill];
    }];
    XCTAssertNotNil(mainHandle);

    XCTestExpectation *sleepExpectation = [self expectationWithDescription:@"sleep"];
    OSTaskHandle *sleepHandle = [OSTask sleep:0.05 completion:^{
        XCTAssertTrue([NSThread isMainThread]);
        [sleepExpectation fulfill];
    }];
    XCTAssertNotNil(sleepHandle);

    XCTestExpectation *inverted = [self expectationWithDescription:@"cancelled sleep"];
    inverted.inverted = YES;
    OSTaskHandle *cancelled = [OSTask sleep:0.2 completion:^{
        [inverted fulfill];
    }];
    [cancelled cancel];
    XCTAssertTrue(cancelled.isCancelled);

    [self waitForExpectations:@[runExpectation, mainExpectation, sleepExpectation, inverted] timeout:1.0];
}

- (void)testSwiftDataStore {
    if (@available(macOS 14.0, *)) {
    } else {
        XCTSkip(@"OSStore requires macOS 14.0 or newer");
    }
    XCTSkipUnless([NSThread isMainThread], @"OSStore is main-actor isolated");
    NSError *error = nil;
    OSStore *store = [OSStore openInMemoryAndReturnError:&error];
    XCTAssertNotNil(store);
    XCTAssertNil(error);

    NSData *first = [@"first" dataUsingEncoding:NSUTF8StringEncoding];
    NSData *second = [@"second" dataUsingEncoding:NSUTF8StringEncoding];
    XCTAssertTrue([store saveWithIdentifier:@"a" payload:first error:&error]);
    XCTAssertTrue([store saveWithIdentifier:@"b" payload:second error:&error]);
    XCTAssertNil(error);

    NSArray<NSString *> *identifiers = [store allIdentifiersAndReturnError:&error];
    XCTAssertEqualObjects(identifiers, (@[@"a", @"b"]));
    XCTAssertEqualObjects([store payloadForIdentifier:@"a" error:&error], first);

    XCTAssertTrue([store removeWithIdentifier:@"a" error:&error]);
    XCTAssertEqualObjects([store allIdentifiersAndReturnError:&error], (@[@"b"]));
    XCTAssertTrue([store removeAllAndReturnError:&error]);
    XCTAssertEqualObjects([store allIdentifiersAndReturnError:&error], (@[]));
}

- (void)testStoreKitFetchEmpty {
    if (@available(macOS 12.0, *)) {
    } else {
        XCTSkip(@"OSProduct requires macOS 12.0 or newer");
    }
    XCTestExpectation *expectation = [self expectationWithDescription:@"storekit"];
    OSTaskHandle *handle = [OSProduct fetch:@[] completion:^(NSArray<OSProduct *> *products, NSError *error) {
        XCTAssertTrue([NSThread isMainThread]);
        XCTAssertNil(error);
        XCTAssertEqual(products.count, 0);
        [expectation fulfill];
    }];
    XCTAssertNotNil(handle);
    [self waitForExpectations:@[expectation] timeout:5.0];
}

@end
