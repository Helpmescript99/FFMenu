#import "ModMenu.h"
#import <mach/mach.h>
#import <mach-o/dyld.h>
#import <string.h>

bool FF_Aimbot = false;
bool FF_NoRecoil = false;
bool FF_ESP = false;
bool FF_SpeedHack = false;
bool FF_AntiBan = false;

// --- MEMORY PATCHING ENGINE ---
static uintptr_t ff_base(void) {
    // Obfuscated path to avoid simple ACE string scans
    char path[64];
    path[0]='/'; path[1]='v'; path[2]='a'; path[3]='r'; path[4]='/'; path[5]='c'; path[6]='o'; path[7]='n'; path[8]='t'; path[9]='a'; path[10]='i'; path[11]='n'; path[12]='e'; path[13]='r'; path[14]='/'; path[15]='B'; path[16]='u'; path[17]='n'; path[18]='d'; path[19]='l'; path[20]='e'; path[21]='/'; path[22]='A'; path[23]='p'; path[24]='p'; path[25]='l'; path[26]='i'; path[27]='c'; path[28]='a'; path[29]='t'; path[30]='i'; path[31]='o'; path[32]='n'; path[33]='/'; path[34]='F'; path[35]='r'; path[36]='e'; path[37]='e'; path[38]='F'; path[39]='i'; path[40]='r'; path[41]='e'; path[42]='.'; path[43]='a'; path[44]='p'; path[45]='p'; path[46]='/'; path[47]='F'; path[48]='r'; path[49]='e'; path[50]='e'; path[51]='F'; path[52]='i'; path[53]='r'; path[54]='e'; path[55]='\0';
    
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char *name = _dyld_get_image_name(i);
        if (name && strstr(name, path)) {
            return (uintptr_t)_dyld_get_image_header(i);
        }
    }
    return 0;
}

static bool ff_write(uintptr_t addr, const void *data, size_t len) {
    return vm_write(mach_task_self(), (vm_address_t)addr, (vm_offset_t)data, (mach_msg_type_number_t)len) == KERN_SUCCESS;
}

// --- UI IMPLEMENTATION ---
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

- (UIView *)createGlassPanel:(CGRect)frame {
    UIView *panel = [[UIView alloc] initWithFrame:frame];
    panel.layer.cornerRadius = 20;
    panel.layer.masksToBounds = YES;
    panel.layer.borderWidth = 1.0;
    panel.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.3].CGColor;
    panel.layer.shadowColor = [UIColor blackColor].CGColor;
    panel.layer.shadowOpacity = 0.5;
    panel.layer.shadowRadius = 10;
    
    UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterialDark];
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
    label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    return label;
}

- (UISwitch *)createSwitch:(CGFloat)y action:(SEL)action on:(BOOL)on {
    UISwitch *sw = [[UISwitch alloc] initWithFrame:CGRectMake(170, y, 51, 31)];
    sw.on = on;
    sw.onTintColor = [UIColor colorWithRed:0.0 green:0.6 blue:1.0 alpha:1.0];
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

    // Floating Button
    _fab = [UIButton buttonWithType:UIButtonTypeSystem];
    _fab.frame = CGRectMake(20, 100, 60, 60);
    _fab.layer.cornerRadius = 30;
    _fab.layer.borderWidth = 1.5;
    _fab.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.4].CGColor;
    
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
    _panel = [self createGlassPanel:CGRectMake(20, 180, 250, 340)];
    _panel.hidden = YES;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(20, 15, 200, 30)];
    title.text = @"FF MOD MENU";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont boldSystemFontOfSize:18];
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
    
    [_panel addSubview:[self createLabel:@"Anti-Ban (ACE)" y:260]];
    [_panel addSubview:[self createSwitch:260 action:@selector(antiBanChanged:) on:FF_AntiBan]];

    [root.view addSubview:_panel];

    // Dragging
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    [_fab addGestureRecognizer:pan];
    [_panel addGestureRecognizer:pan];

    _window.hidden = NO;
    [_window makeKeyAndVisible];
}

- (void)togglePanel {
    _panelVisible = !_panelVisible;
    _panel.hidden = !_panelVisible;
}

// --- ACTIONS & PATCHING ---
- (void)aimChanged:(UISwitch *)sender { 
    FF_Aimbot = sender.isOn; 
    uintptr_t base = ff_base();
    if (FF_Aimbot && base) {
        // Placeholder Offset for Aimbot (ARM64 NOP)
        // Replace 0x123456 with the real offset for v2.132.1
        uint32_t patch = 0xD503201F; 
        ff_write(base + 0x123456, &patch, sizeof(patch));
    }
}
- (void)recoilChanged:(UISwitch *)sender { FF_NoRecoil = sender.isOn; }
- (void)espChanged:(UISwitch *)sender { FF_ESP = sender.isOn; }
- (void)speedChanged:(UISwitch *)sender { 
    FF_SpeedHack = sender.isOn; 
    uintptr_t base = ff_base();
    if (FF_SpeedHack && base) {
        // Placeholder: Patching a float value for speed
        float fastSpeed = 5.0f; 
        ff_write(base + 0x654321, &fastSpeed, sizeof(fastSpeed));
    }
}
- (void)antiBanChanged:(UISwitch *)sender { 
    FF_AntiBan = sender.isOn; 
    // Real anti-ban requires hooking ptrace and sysctl, which requires Substrate.
    // This toggle acts as a placeholder for advanced bypasses.
}

- (void)handlePan:(UIPanGestureRecognizer *)gesture {
    UIView *view = _window.rootViewController.view;
    CGPoint translation = [gesture translationInView:view];
    _fab.center = CGPointMake(_fab.center.x + translation.x, _fab.center.y + translation.y);
    _panel.center = CGPointMake(_panel.center.x + translation.x, _panel.center.y + translation.y);
    [gesture setTranslation:CGPointZero inView:view];
}
@end
