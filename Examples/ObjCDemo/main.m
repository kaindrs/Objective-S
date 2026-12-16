#import <Foundation/Foundation.h>
#import <dispatch/dispatch.h>
@import ObjectiveS;

static void RunDemo(void) {
    NSLog(@"Objective-S %@ (inception %@)", OSVersion.string, OSVersion.inceptionDate);

    // Runtime: Result + Option
    OSResult *ok = [OSResult resultWithSuccess:@"hello"];
    NSLog(@"result: success=%d value=%@", ok.isSuccess, ok.value);
    OSOption *some = [OSOption optionWithValue:@7];
    [some ifSome:^(id value) {
        NSLog(@"option: %@", value);
    }];

    // ObjCUI: a declarative SwiftUI tree built from Objective-C
    OSView *title = [[OSText text:@"Hello from Objective-C"] fontWithSize:24];
    OSButton *button = [OSButton button:@"Tap" action:^{
        NSLog(@"button tapped");
    }];
    OSStack *root = [OSStack vertical:@[title, button] spacing:12];
    NSLog(@"ui: %lu children, spacing=%.0f", (unsigned long)root.children.count, root.spacing);

    // Data: JSON bridging
    OSResult *json = [OSJSON stringWithObject:@{@"project": @"Objective-S", @"ok": @YES}];
    NSLog(@"json: %@", json.value);

    // Observe: Combine-backed publisher
    OSPublisher *publisher = [OSPublisher new];
    OSSubscription *token = [publisher sink:^(id value) {
        NSLog(@"observed: %@", value);
    }];
    [publisher send:@"event"];
    [token cancel];

    // Concurrency: Swift async work bridged to Objective-C blocks.
    // The completion is delivered on the main actor; dispatch_main() below
    // keeps the process alive and services the main queue until it fires.
    __block OSTaskHandle *handle = nil;
    handle = [OSTask asyncWork:^OSResult *{
        return [OSResult resultWithSuccess:@"from Swift concurrency"];
    } completion:^(OSResult *result) {
        NSLog(@"async: %@ (cancelled=%d)", result.value, handle.isCancelled);
        exit(0);
    }];
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        dispatch_async(dispatch_get_main_queue(), ^{
            RunDemo();
        });
        dispatch_main();
    }
}
