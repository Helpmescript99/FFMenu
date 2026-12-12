#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <stdbool.h>
extern bool FF_Aimbot;
extern bool FF_NoRecoil;
extern bool FF_ESP;
@interface ModMenu : NSObject
+ (instancetype)shared;
- (void)show;
@end