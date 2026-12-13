// SPDX-License-Identifier: GPL-3.0-or-later
#import <UIKit/UIKit.h>

@interface ProbeDelegate : UIResponder <UIApplicationDelegate>
@property(strong, nonatomic) UIWindow *window;
@end

@implementation ProbeDelegate
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSError *error = nil;
    NSURL *base = [fm URLForDirectory:NSApplicationSupportDirectory inDomain:NSUserDomainMask
                   appropriateForURL:nil create:YES error:&error];
    BOOL ok = base != nil;
    if (ok) {
        NSURL *root = [base URLByAppendingPathComponent:@"OpenMW-Mobile" isDirectory:YES];
        for (NSString *name in @[@"config", @"saves", @"data", @"logs"]) {
            NSURL *dir = [root URLByAppendingPathComponent:name isDirectory:YES];
            if (![fm createDirectoryAtURL:dir withIntermediateDirectories:YES attributes:nil error:&error]) {
                ok = NO;
                break;
            }
        }
    }
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    UIViewController *vc = [UIViewController new];
    vc.view.backgroundColor = UIColor.systemBackgroundColor;
    UILabel *label = [UILabel new];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.numberOfLines = 0;
    label.textAlignment = NSTextAlignmentCenter;
    label.textColor = UIColor.labelColor;
    label.text = ok ? @"OpenMW-Mobile 0.2.0\nSandbox directories ready\nEngine not linked"
                    : [NSString stringWithFormat:@"Sandbox failure: %@", error.localizedDescription ?: @"Unknown error"];
    [vc.view addSubview:label];
    [NSLayoutConstraint activateConstraints:@[
        [label.centerXAnchor constraintEqualToAnchor:vc.view.centerXAnchor],
        [label.centerYAnchor constraintEqualToAnchor:vc.view.centerYAnchor],
        [label.leadingAnchor constraintGreaterThanOrEqualToAnchor:vc.view.leadingAnchor constant:20],
        [label.trailingAnchor constraintLessThanOrEqualToAnchor:vc.view.trailingAnchor constant:-20]
    ]];
    self.window.rootViewController = vc;
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool { return UIApplicationMain(argc, argv, nil, NSStringFromClass(ProbeDelegate.class)); }
}
