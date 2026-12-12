#import "ModMenu.h"
#import <sys/ptrace.h>

// Basic PT_DENY_ATTACH bypass to stop anti-cheat from blocking us
int ptrace(int request, pid_t pid, caddr_t addr, int data) {
    return 0; 
}

__attribute__((constructor))
static void FFMenuInit(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        // Show alert
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Menu Loaded!" message:@"The UI and Engine are active." preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        
        UIWindow *keyWindow = nil;
        for (UIWindow *window in UIApplication.sharedApplication.windows) {
            if (window.isKeyWindow) { keyWindow = window; break; }
        }
        [keyWindow.rootViewController presentViewController:alert animated:YES completion:nil];
        
        // Show menu
        [[ModMenu shared] show];
    });
}
