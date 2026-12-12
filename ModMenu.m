#import "ModMenu.h"
bool FF_Aimbot = false;
bool FF_NoRecoil = false;
bool FF_ESP = false;

@implementation ModMenu {
    UIWindow *_window; UIView *_panel; UIButton *_fab;
    UISwitch *_aimSwitch; UISwitch *_recoilSwitch; UISwitch *_espSwitch;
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

- (UILabel *)labelWithText:(NSString *)text y:(CGFloat)y {
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(16, y, 160, 32)];
    label.text = text; label.textColor = UIColor.whiteColor;
    label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    return label;
}

- (UISwitch *)switchAtY:(CGFloat)y action:(SEL)action on:(BOOL)on {
    UISwitch *sw = [[UISwitch alloc] initWithFrame:CGRectMake(200, y, 51, 31)];
    sw.on = on; [sw addTarget:self action:action forControlEvents:UIControlEventValueChanged];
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
    _window.windowLevel = UIWindowLevelAlert + 1; _window.backgroundColor = UIColor.clearColor;
    UIViewController *root = [UIViewController new]; root.view.backgroundColor = UIColor.clearColor;
    _window.rootViewController = root;

    _fab = [UIButton buttonWithType:UIButtonTypeSystem];
    _fab.frame = CGRectMake(20, 120, 56, 56); _fab.layer.cornerRadius = 28;
    _fab.backgroundColor = [UIColor colorWithRed:0.10 green:0.45 blue:0.90 alpha:0.92];
    [_fab setTitle:@"FF" forState:UIControlStateNormal]; [_fab setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    _fab.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    [_fab addTarget:self action:@selector(togglePanel) forControlEvents:UIControlEventTouchUpInside];
    [root.view addSubview:_fab];

    _panel = [[UIView alloc] initWithFrame:CGRectMake(20, 190, 280, 220)];
    _panel.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.96]; _panel.layer.cornerRadius = 14;
    _panel.layer.masksToBounds = YES; _panel.hidden = YES;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(16, 12, 248, 24)];
    title.text = @"Free Fire Menu"; title.textColor = UIColor.whiteColor; title.font = [UIFont boldSystemFontOfSize:17];
    [_panel addSubview:title];

    [_panel addSubview:[self labelWithText:@"Aimbot" y:52]];
    _aimSwitch = [self switchAtY:52 action:@selector(aimChanged:) on:FF_Aimbot]; [_panel addSubview:_aimSwitch];
    [_panel addSubview:[self labelWithText:@"No Recoil" y:96]];
    _recoilSwitch = [self switchAtY:96 action:@selector(recoilChanged:) on:FF_NoRecoil]; [_panel addSubview:_recoilSwitch];
    [_panel addSubview:[self labelWithText:@"ESP" y:140]];
    _espSwitch = [self switchAtY:140 action:@selector(espChanged:) on:FF_ESP]; [_panel addSubview:_espSwitch];
    [root.view addSubview:_panel];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    [_fab addGestureRecognizer:pan];
    _window.hidden = NO; [_window makeKeyAndVisible];
}

- (void)togglePanel { _panelVisible = !_panelVisible; _panel.hidden = !_panelVisible; }
- (void)aimChanged:(UISwitch *)sender { FF_Aimbot = sender.isOn; }
- (void)recoilChanged:(UISwitch *)sender { FF_NoRecoil = sender.isOn; }
- (void)espChanged:(UISwitch *)sender { FF_ESP = sender.isOn; }
- (void)handlePan:(UIPanGestureRecognizer *)gesture {
    UIView *view = _window.rootViewController.view;
    CGPoint translation = [gesture translationInView:view];
    _fab.center = CGPointMake(_fab.center.x + translation.x, _fab.center.y + translation.y);
    [gesture setTranslation:CGPointZero inView:view];
}
@end