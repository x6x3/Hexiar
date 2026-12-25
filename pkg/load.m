#import <UIKit/UIKit.h>
extern void hxi(void);
static BOOL sfl(void (^blk)(void)) {
    @try { blk(); return YES; }
    @catch (NSException *e) { NSLog(@"[Hexiar] sfl: %@ %@", e.name, e.reason); return NO; }
}
static NSString *const key = @"Hexiar.on";
@interface HxHd : NSObject <UIGestureRecognizerDelegate>
@end
@implementation HxHd
+ (instancetype)me { static HxHd *me; static dispatch_once_t one; dispatch_once(&one, ^{ me = [self new]; }); return me; }
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)a shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)b { return YES; }
- (void)add:(NSNotification *)note {
  UIWindow *win = note.object;
  if (![win isKindOfClass:UIWindow.class] || [win isKindOfClass:NSClassFromString(@"Hexiar.OvWn")]) return;
  for (UIGestureRecognizer *old in win.gestureRecognizers) if (old.delegate == self) return;
  UILongPressGestureRecognizer *hold = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(held:)];
  hold.numberOfTouchesRequired = 3;
  hold.minimumPressDuration = 0.6;
  hold.allowableMovement = 40;
  hold.cancelsTouchesInView = NO;
  hold.delegate = self;
  [win addGestureRecognizer:hold];
}
- (void)held:(UIGestureRecognizer *)hold { if (hold.state == UIGestureRecognizerStateBegan) sfl(^{ [self flip]; }); }
- (void)flip {
  NSUserDefaults *def = NSUserDefaults.standardUserDefaults;
  BOOL on = ![def boolForKey:key];
  [def setBool:on forKey:key];
  [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium] impactOccurred];
  if (on) sfl(^{ hxi(); });
  Class kind = NSClassFromString(@"Hexiar.OvWn");
  if (kind) {
    for (UIScene *scn in UIApplication.sharedApplication.connectedScenes)
      if ([scn isKindOfClass:UIWindowScene.class])
        for (UIWindow *win in ((UIWindowScene *)scn).windows) if ([win isKindOfClass:kind]) win.hidden = !on;
  }
}
@end
__attribute__((constructor)) static void load(void) {
  @autoreleasepool {
    NSBundle *app = NSBundle.mainBundle;
    if (![app.bundlePath hasSuffix:@".app"] || [app.bundleIdentifier isEqualToString:@"com.apple.springboard"]) return;
    [NSNotificationCenter.defaultCenter addObserver:HxHd.me selector:@selector(add:) name:UIWindowDidBecomeKeyNotification object:nil];
    if ([NSUserDefaults.standardUserDefaults boolForKey:key]) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            sfl(^{ hxi(); });
        });
    }
  }
}
