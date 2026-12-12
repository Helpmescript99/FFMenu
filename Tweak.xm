#import "ModMenu.h"

__attribute__((constructor))
static void FFMenuInit(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [[ModMenu shared] show];
    });
}
