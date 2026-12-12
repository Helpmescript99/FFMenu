#import "ModMenu.h"

__attribute__((constructor))
static void FFMenuInit(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(4.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Injected!" message:@"kSign successfully loaded the dylib." preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        
        UIWindow *keyWindow = nil;
        for (UIWindow *window in UIApplication.sharedApplication.windows) {
            if (window.isKeyWindow) { keyWindow = window; break; }
        }
        if (!keyWindow) { keyWindow = UIApplication.sharedApplication.windows.firstObject; }
        
        [keyWindow.rootViewController presentViewController:alert animated:YES completion:nil];
        [[ModMenu shared] show];
    });
}
