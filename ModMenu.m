#import "ModMenu.h"

bool FF_Aimbot = false;
bool FF_NoRecoil = false;
bool FF_ESP = false;
bool FF_SpeedHack = false;
bool FF_AntiBan = false;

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

- (UIWindow *)getWindow {
    UIWindow *window = nil;
    if (@available(iOS 13.0, *)) {
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
                window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
                break;
            }
        }
    }
    if (!window) {
        window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    }
    return window;
}

- (UIView *)createGlassPanel:(CGRect)frame {
    UIView *panel = [[UIView alloc] initWithFrame:frame];
    panel.layer.cornerRadius = 20;
    panel.layer.masksToBounds = YES;
    panel.layer.borderWidth = 1.0;
    panel.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.3].CGColor;
    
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
    
    _window = [self getWindow];
    _window.windowLevel = UIWindowLevelAlert + 1;
    _window.backgroundColor = UIColor.clearColor;
    
    UIViewController *root = [UIViewController new];
    root.view.backgroundColor = UIColor.clearColor;
    _window.rootViewController = root;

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

    _panel = [self createGlassPanel:CGRectMake(20, 180, 250, 340)];
    _panel.hidden = YES;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(20, 15, 200, 30)];
    title.text = @"FF MOD MENU";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont boldSystemFontOfSize:18];
    [_panel addSubview:title];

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

- (void)aimChanged:(UISwitch *)sender { FF_Aimbot = sender.isOn; }
- (void)recoilChanged:(UISwitch *)sender { FF_NoRecoil = sender.isOn; }
- (void)espChanged:(UISwitch *)sender { FF_ESP = sender.isOn; }
- (void)speedChanged:(UISwitch *)sender { FF_SpeedHack = sender.isOn; }
- (void)antiBanChanged:(UISwitch *)sender { FF_AntiBan = sender.isOn; }

- (void)handlePan:(UIPanGestureRecognizer *)gesture {
    UIView *view = _window.rootViewController.view;
    CGPoint translation = [gesture translationInView:view];
    _fab.center = CGPointMake(_fab.center.x + translation.x, _fab.center.y + translation.y);
    [gesture setTranslation:CGPointZero inView:view];
}
@end
