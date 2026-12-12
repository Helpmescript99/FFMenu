#import "ModMenu.h"
#import <mach/mach.h>
#import <mach-o/dyld.h>
#import <string.h>

bool FF_Aimbot = false;
bool FF_NoRecoil = false;
bool FF_ESP = false;
bool FF_SpeedHack = false;
bool FF_AntiBan = false;

// Basic Memory Patching Framework
static uintptr_t ff_base(void) {
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char *name = _dyld_get_image_name(i);
        if (name && strstr(name, "/FreeFire.app/")) {
            return (uintptr_t)_dyld_get_image_header(i);
        }
    }
    return 0;
}

static bool ff_write(uintptr_t addr, const void *data, size_t len) {
    return vm_write(mach_task_self(), (vm_address_t)addr, (vm_offset_t)data, (mach_msg_type_number_t)len) == KERN_SUCCESS;
}

@implementation ModMenu {
    UIWindow *_window;
    UIView *_panel;
    UIButton *_fab;
    BOOL _panelVisible;
}

+ (instancetype)shared {
    static ModMenu *shared;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ shared = [ModMenu new]; });
    return shared;
}

- (UIWindowScene *)activeScene {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) return (UIWindowScene *)scene;
    }
    return nil;
}

- (UIView *)createGlassPanel {
    UIView *panel = [[UIView alloc] init];
    panel.layer.cornerRadius = 18;
    panel.layer.masksToBounds = YES;
    panel.layer.borderWidth = 1.0;
    panel.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.2].CGColor;
    
    // Glassmorphism blur
    UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleDark];
    UIVisualEffectView *blurView = [[UIVisualEffectView alloc] initWithEffect:blur];
    blurView.frame = panel.bounds;
    blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [panel addSubview:blurView];
    
    return panel;
}

- (UILabel *)createLabel:(NSString *)text y:(CGFloat)y {
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(20, y, 150, 30)];
    label.text = text;
    label.textColor = UIColor.whiteColor;
    label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    return label;
}

- (UISwitch *)createSwitch:(CGFloat)y action:(SEL)action on:(BOOL)on {
    UISwitch *sw = [[UISwitch alloc] initWithFrame:CGRectMake(180, y, 51, 31)];
    sw.on = on;
    sw.onTintColor = [UIColor colorWithRed:0.0 green:0.5 blue:1.0 alpha:1.0]; // iOS Blue
    [sw addTarget:self action:action forControlEvents:UIControlEventValueChanged];
    return sw;
}

- (void)show {
    if (_window) { _window.hidden = NO; return; }
    UIWindowScene *scene = [self activeScene];
    if (!scene) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [self show]; });
        return;
    }
    
    _window = [[UIWindow alloc] initWithWindowScene:scene];
    _window.windowLevel = UIWindowLevelAlert + 1;
    _window.backgroundColor = UIColor.clearColor;
    
    UIViewController *root = [UIViewController new];
    root.view.backgroundColor = UIColor.clearColor;
    _window.rootViewController = root;

    // Floating Button (Glass style)
    _fab = [UIButton buttonWithType:UIButtonTypeSystem];
    _fab.frame = CGRectMake(20, 100, 60, 60);
    _fab.layer.cornerRadius = 30;
    _fab.layer.borderWidth = 1.5;
    _fab.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.3].CGColor;
    
    UIVisualEffectView *fabBlur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark]];
    fabBlur.frame = _fab.bounds;
    fabBlur.layer.cornerRadius = 30;
    fabBlur.layer.masksToBounds = YES;
    fabBlur.userInteractionEnabled = NO;
    [_fab insertSubview:fabBlur atIndex:0];
    
    [_fab setTitle:@"FF" forState:UIControlStateNormal];
    [_fab setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    _fab.titleLabel.font = [UIFont boldSystemFontOfSize:22];
    [_fab addTarget:self action:@selector(togglePanel) forControlEvents:UIControlEventTouchUpInside];
    [root.view addSubview:_fab];

    // Main Menu Panel
    _panel = [self createGlassPanel];
    _panel.frame = CGRectMake(20, 180, 260, 320);
    _panel.hidden = YES;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(20, 15, 220, 30)];
    title.text = @"FF MENU";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont boldSystemFontOfSize:20];
    [_panel addSubview:title];

    // Features
    [_panel addSubview:[self createLabel:@"Aimbot" y:60]];
    [_panel addSubview:[self createSwitch:60 action:@selector(aimChanged:) on:FF_Aimbot]];

    [_panel addSubview:[self createLabel:@"No Recoil" y:110]];
    [_panel addSubview:[self createSwitch:110 action:@selector(recoilChanged:) on:FF_NoRecoil]];

    [_panel addSubview:[self createLabel:@"ESP" y:160]];
    [_panel addSubview:[self createSwitch:160 action:@selector(espChanged:) on:FF_ESP]];
    
    [_panel addSubview:[self createLabel:@"Speed Hack" y:210]];
    [_panel addSubview:[self createSwitch:210 action:@selector(speedChanged:) on:FF_SpeedHack]];
    
    [_panel addSubview:[self createLabel:@"Anti-Ban" y:260]];
    [_panel addSubview:[self createSwitch:260 action:@selector(antiBanChanged:) on:FF_AntiBan]];

    [root.view addSubview:_panel];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    [_fab addGestureRecognizer:pan];

    _window.hidden = NO;
    [_window makeKeyAndVisible];
}

- (void)togglePanel {
    _panelVisible = !_panelVisible;
    _panel.hidden = !_panelVisible;
}

// Toggle Actions (This is where memory patching goes)
- (void)aimChanged:(UISwitch *)sender { 
    FF_Aimbot = sender.isOn; 
    // Example: if(FF_Aimbot) { uint32_t patch = 0xD503201F; ff_write(ff_base() + 0x123456, &patch, 4); }
}
- (void)recoilChanged:(UISwitch *)sender { FF_NoRecoil = sender.isOn; }
- (void)espChanged:(UISwitch *)sender { FF_ESP = sender.isOn; }
- (void)speedChanged:(UISwitch *)sender { FF_SpeedHack = sender.isOn; }
- (void)antiBanChanged:(UISwitch *)sender { FF_AntiBan = sender.isOn; }

- (void)handlePan:(UIPanGestureRecognizer *)gesture {
    UIView *view = _window.rootViewController.view;
    CGPoint translation = [gesture translationInView:view];
    _fab.center = CGPointMake(_fab.center.x + translation.x, _fab.center.y + translation.y);
    _panel.center = CGPointMake(_panel.center.x + translation.x, _panel.center.y + translation.y);
    [gesture setTranslation:CGPointZero inView:view];
}
@end
