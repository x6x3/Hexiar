#import <UIKit/UIKit.h>
extern void hxi(void);
static NSString *const key = @"Hexiar.on";
@interface HxHold : NSObject <UIGestureRecognizerDelegate>
@end
@implementation HxHold
+ (instancetype)me { static HxHold *me; static dispatch_once_t one; dispatch_once(&one, ^{ me = [self new]; }); return me; }
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)a shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)b { return YES; }
- (void)add:(NSNotification *)note {
  UIWindow *win = note.object;
  if (![win isKindOfClass:UIWindow.class] || [win isKindOfClass:NSClassFromString(@"Hexiar.OvWin")]) return;
  for (UIGestureRecognizer *old in win.gestureRecognizers) if (old.delegate == self) return;
  UILongPressGestureRecognizer *hold = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(held:)];
  hold.numberOfTouchesRequired = 3;
  hold.minimumPressDuration = 0.6;
  hold.allowableMovement = 40;
  hold.cancelsTouchesInView = NO;
  hold.delegate = self;
  [win addGestureRecognizer:hold];
}
- (void)held:(UIGestureRecognizer *)hold { if (hold.state == UIGestureRecognizerStateBegan) [self flip]; }
- (void)flip {
  NSUserDefaults *def = NSUserDefaults.standardUserDefaults;
  BOOL on = ![def boolForKey:key];
  [def setBool:on forKey:key];
  [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium] impactOccurred];
  if (on) hxi();
  Class kind = NSClassFromString(@"Hexiar.OvWin");
  for (UIScene *scn in UIApplication.sharedApplication.connectedScenes)
    if ([scn isKindOfClass:UIWindowScene.class])
      for (UIWindow *win in ((UIWindowScene *)scn).windows) if ([win isKindOfClass:kind]) win.hidden = !on;
}
@end
__attribute__((constructor)) static void load(void) {
  @autoreleasepool {
    NSBundle *app = NSBundle.mainBundle;
    if (![app.bundlePath hasSuffix:@".app"] || [app.bundleIdentifier isEqualToString:@"com.apple.springboard"]) return;
    [NSNotificationCenter.defaultCenter addObserver:HxHold.me selector:@selector(add:) name:UIWindowDidBecomeKeyNotification object:nil];
    if ([NSUserDefaults.standardUserDefaults boolForKey:key]) hxi();
  }
}
