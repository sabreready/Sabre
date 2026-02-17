// AnimalCompanionMod — Tweak.mm
// Inject via KSign / SideLoadly
// Built from scratch — no skid ✓

#import "Tweak.h"

// ═══════════════════════════════════════════════════════════════════════════════
// MARK: — Spinning Item Layer
// ═══════════════════════════════════════════════════════════════════════════════

@interface ACSpinningItemView : UIView
@property (nonatomic, assign) BOOL isSpinning;
@property (nonatomic, strong) UILabel *iconLabel;
@property (nonatomic, strong) NSString *itemName;
- (instancetype)initWithItemName:(NSString *)name icon:(NSString *)icon;
- (void)startSpin;
- (void)stopSpin;
@end

@implementation ACSpinningItemView

- (instancetype)initWithItemName:(NSString *)name icon:(NSString *)icon {
    self = [super initWithFrame:CGRectMake(0, 0, 64, 64)];
    if (self) {
        _itemName = name;
        self.backgroundColor = [UIColor clearColor];

        // Glow ring
        self.layer.cornerRadius = 32;
        self.layer.borderWidth = 2.0;
        self.layer.borderColor = [UIColor colorWithRed:0.4 green:1.0 blue:0.8 alpha:0.9].CGColor;
        self.layer.shadowColor  = [UIColor colorWithRed:0.4 green:1.0 blue:0.8 alpha:1.0].CGColor;
        self.layer.shadowRadius = 12;
        self.layer.shadowOpacity = 0.9;
        self.layer.shadowOffset = CGSizeZero;

        // Background fill
        UIView *fill = [[UIView alloc] initWithFrame:self.bounds];
        fill.backgroundColor = [UIColor colorWithRed:0.05 green:0.08 blue:0.12 alpha:0.85];
        fill.layer.cornerRadius = 32;
        fill.clipsToBounds = YES;
        [self addSubview:fill];

        // Icon
        _iconLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 8, 64, 32)];
        _iconLabel.text = icon;
        _iconLabel.textAlignment = NSTextAlignmentCenter;
        _iconLabel.font = [UIFont systemFontOfSize:26];
        [self addSubview:_iconLabel];

        // Name
        UILabel *nameLbl = [[UILabel alloc] initWithFrame:CGRectMake(0, 38, 64, 18)];
        nameLbl.text = name;
        nameLbl.textColor = [UIColor colorWithRed:0.7 green:1.0 blue:0.9 alpha:1.0];
        nameLbl.font = [UIFont boldSystemFontOfSize:7];
        nameLbl.textAlignment = NSTextAlignmentCenter;
        nameLbl.adjustsFontSizeToFitWidth = YES;
        [self addSubview:nameLbl];
    }
    return self;
}

- (void)startSpin {
    if (_isSpinning) return;
    _isSpinning = YES;
    CABasicAnimation *spin = [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
    spin.fromValue = @(0);
    spin.toValue   = @(M_PI * 2);
    spin.duration  = 2.5;
    spin.repeatCount = HUGE_VALF;
    spin.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear];
    [_iconLabel.layer addAnimation:spin forKey:@"itemSpin"];

    // Pulse glow
    CABasicAnimation *pulse = [CABasicAnimation animationWithKeyPath:@"shadowRadius"];
    pulse.fromValue = @(6);
    pulse.toValue   = @(20);
    pulse.duration  = 1.2;
    pulse.autoreverses = YES;
    pulse.repeatCount  = HUGE_VALF;
    [self.layer addAnimation:pulse forKey:@"glowPulse"];
}

- (void)stopSpin {
    _isSpinning = NO;
    [_iconLabel.layer removeAnimationForKey:@"itemSpin"];
    [self.layer removeAnimationForKey:@"glowPulse"];
}

@end


// ═══════════════════════════════════════════════════════════════════════════════
// MARK: — Monster Spawn Card
// ═══════════════════════════════════════════════════════════════════════════════

@interface ACMonsterCard : UIView
- (instancetype)initWithMonsterName:(NSString *)name;
@end

@implementation ACMonsterCard

- (instancetype)initWithMonsterName:(NSString *)name {
    self = [super initWithFrame:CGRectMake(0, 0, 160, 44)];
    if (!self) return nil;

    self.backgroundColor = [UIColor colorWithRed:0.06 green:0.04 blue:0.10 alpha:0.92];
    self.layer.cornerRadius = 10;
    self.layer.borderWidth  = 1.5;
    self.layer.borderColor  = [UIColor colorWithRed:1.0 green:0.35 blue:0.6 alpha:0.85].CGColor;
    self.layer.shadowColor  = [UIColor colorWithRed:1.0 green:0.3 blue:0.6 alpha:1.0].CGColor;
    self.layer.shadowRadius = 8;
    self.layer.shadowOpacity = 0.7;
    self.layer.shadowOffset  = CGSizeZero;

    UILabel *skull = [[UILabel alloc] initWithFrame:CGRectMake(6, 8, 28, 28)];
    skull.text = @"👾";
    skull.font = [UIFont systemFontOfSize:20];
    [self addSubview:skull];

    UILabel *nameLbl = [[UILabel alloc] initWithFrame:CGRectMake(36, 0, 118, 44)];
    nameLbl.text = name;
    nameLbl.textColor = [UIColor colorWithRed:1.0 green:0.7 blue:0.85 alpha:1.0];
    nameLbl.font = [UIFont boldSystemFontOfSize:12];
    nameLbl.adjustsFontSizeToFitWidth = YES;
    [self addSubview:nameLbl];

    // Spawn flash animation
    self.alpha = 0;
    [UIView animateWithDuration:0.3 animations:^{ self.alpha = 1.0; } completion:^(BOOL done) {
        [UIView animateWithDuration:0.4 delay:2.2 options:0 animations:^{
            self.alpha = 0;
        } completion:^(BOOL d) {
            [self removeFromSuperview];
        }];
    }];

    return self;
}

@end


// ═══════════════════════════════════════════════════════════════════════════════
// MARK: — Main Mod Menu
// ═══════════════════════════════════════════════════════════════════════════════

@interface ACModMenuView : UIView
@property (nonatomic, strong) UIScrollView *itemScroll;
@property (nonatomic, strong) NSMutableArray<ACSpinningItemView *> *spinItems;
@property (nonatomic, strong) UIButton *spawnBtn;
@property (nonatomic, strong) UIButton *spinToggleBtn;
@property (nonatomic, assign) BOOL spinningActive;
@property (nonatomic, assign) BOOL isDragging;
@property (nonatomic, assign) CGPoint lastTouchPoint;
@end

@implementation ACModMenuView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;

    _spinItems = [NSMutableArray array];
    _spinningActive = NO;

    // ── Panel background ──
    self.backgroundColor = [UIColor colorWithRed:0.04 green:0.06 blue:0.10 alpha:0.96];
    self.layer.cornerRadius = 18;
    self.layer.borderWidth  = 1.5;
    self.layer.borderColor  = [UIColor colorWithRed:0.3 green:0.9 blue:0.7 alpha:0.6].CGColor;
    self.layer.shadowColor  = [UIColor blackColor].CGColor;
    self.layer.shadowRadius = 24;
    self.layer.shadowOpacity = 0.8;
    self.layer.shadowOffset  = CGSizeZero;
    self.clipsToBounds = NO;

    [self buildHeader];
    [self buildItemRail];
    [self buildButtons];

    // Drag support
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc]
        initWithTarget:self action:@selector(handlePan:)];
    [self addGestureRecognizer:pan];

    return self;
}

// ─── Header ──────────────────────────────────────────────────────────────────
- (void)buildHeader {
    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0, 10, self.bounds.size.width, 22)];
    title.text = @"🐾  AC MOD";
    title.textColor = [UIColor colorWithRed:0.4 green:1.0 blue:0.8 alpha:1.0];
    title.font = [UIFont boldSystemFontOfSize:15];
    title.textAlignment = NSTextAlignmentCenter;
    [self addSubview:title];

    UIView *divider = [[UIView alloc] initWithFrame:CGRectMake(12, 36, self.bounds.size.width - 24, 1)];
    divider.backgroundColor = [UIColor colorWithRed:0.3 green:0.9 blue:0.7 alpha:0.3];
    [self addSubview:divider];
}

// ─── Spinning Item Rail ───────────────────────────────────────────────────────
- (void)buildItemRail {
    UILabel *sectionLbl = [[UILabel alloc] initWithFrame:CGRectMake(12, 44, 200, 16)];
    sectionLbl.text = @"ITEMS";
    sectionLbl.textColor = [UIColor colorWithRed:0.5 green:0.8 blue:0.7 alpha:0.7];
    sectionLbl.font = [UIFont boldSystemFontOfSize:9];
    [self addSubview:sectionLbl];

    _itemScroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 62, self.bounds.size.width, 80)];
    _itemScroll.showsHorizontalScrollIndicator = NO;
    _itemScroll.backgroundColor = [UIColor clearColor];
    [self addSubview:_itemScroll];

    NSArray *items = @[
        @[@"Bone",    @"🦴"],
        @[@"Ball",    @"⚽"],
        @[@"Fish",    @"🐟"],
        @[@"Gem",     @"💎"],
        @[@"Star",    @"⭐"],
        @[@"Collar",  @"📿"],
        @[@"Paw",     @"🐾"],
        @[@"Crown",   @"👑"],
    ];

    CGFloat x = 8;
    for (NSArray *item in items) {
        ACSpinningItemView *sv = [[ACSpinningItemView alloc]
            initWithItemName:item[0] icon:item[1]];
        sv.frame = CGRectMake(x, 8, 64, 64);
        [_itemScroll addSubview:sv];
        [_spinItems addObject:sv];
        x += 72;
    }
    _itemScroll.contentSize = CGSizeMake(x + 8, 80);
}

// ─── Buttons ──────────────────────────────────────────────────────────────────
- (void)buildButtons {
    CGFloat w = self.bounds.size.width;

    // Spin Toggle
    _spinToggleBtn = [self makeButtonWithTitle:@"▶  START SPIN"
                                         color:[UIColor colorWithRed:0.2 green:0.85 blue:0.65 alpha:1.0]
                                         frame:CGRectMake(10, 152, w - 20, 36)];
    [_spinToggleBtn addTarget:self action:@selector(toggleSpin) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:_spinToggleBtn];

    // Spawn Monster
    _spawnBtn = [self makeButtonWithTitle:@"👾  SPAWN MONSTER"
                                    color:[UIColor colorWithRed:1.0 green:0.35 blue:0.6 alpha:1.0]
                                    frame:CGRectMake(10, 196, w - 20, 36)];
    [_spawnBtn addTarget:self action:@selector(spawnMonster) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:_spawnBtn];
}

- (UIButton *)makeButtonWithTitle:(NSString *)title color:(UIColor *)color frame:(CGRect)frame {
    UIButton *btn = [[UIButton alloc] initWithFrame:frame];
    btn.backgroundColor = [color colorWithAlphaComponent:0.15];
    btn.layer.cornerRadius = 10;
    btn.layer.borderWidth  = 1.5;
    btn.layer.borderColor  = color.CGColor;
    [btn setTitle:title forState:UIControlStateNormal];
    [btn setTitleColor:color forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont boldSystemFontOfSize:11];
    return btn;
}

// ─── Actions ──────────────────────────────────────────────────────────────────
- (void)toggleSpin {
    _spinningActive = !_spinningActive;
    if (_spinningActive) {
        for (ACSpinningItemView *sv in _spinItems) [sv startSpin];
        [_spinToggleBtn setTitle:@"⏹  STOP SPIN" forState:UIControlStateNormal];
    } else {
        for (ACSpinningItemView *sv in _spinItems) [sv stopSpin];
        [_spinToggleBtn setTitle:@"▶  START SPIN" forState:UIControlStateNormal];
    }
    [self flashButton:_spinToggleBtn];
}

- (void)spawnMonster {
    NSArray *monsters = ACMonsterNames();
    NSString *name = monsters[arc4random_uniform((uint32_t)monsters.count)];

    // Trigger spawn logic (memory write hook goes here when offsets are known)
    [self triggerMonsterSpawn:name];

    // Show spawn card on screen
    UIWindow *win = [UIApplication sharedApplication].keyWindow;
    ACMonsterCard *card = [[ACMonsterCard alloc] initWithMonsterName:name];
    card.center = CGPointMake(win.bounds.size.width / 2,
                              win.bounds.size.height - 120);
    [win addSubview:card];

    [self flashButton:_spawnBtn];
}

- (void)triggerMonsterSpawn:(NSString *)name {
    // ── Spawn Hook ──────────────────────────────────────────────────────────
    // When you find the spawn function offset via IDA / Ghidra, replace below:
    //
    //   uintptr_t base = GetBaseAddress();
    //   uintptr_t spawnFn = base + 0xYOUROFFSET;
    //   void (*SpawnMonster)(const char *) = (void(*)(const char *))spawnFn;
    //   SpawnMonster([name UTF8String]);
    //
    // For il2cpp games you'd resolve via:
    //   il2cpp_resolve_icall("GameNamespace.MonsterSpawner::Spawn")
    // ─────────────────────────────────────────────────────────────────────────
    NSLog(@"[ACMod] Spawning monster: %@", name);
}

- (void)flashButton:(UIButton *)btn {
    [UIView animateWithDuration:0.1 animations:^{
        btn.alpha = 0.4;
    } completion:^(BOOL done) {
        [UIView animateWithDuration:0.15 animations:^{ btn.alpha = 1.0; }];
    }];
}

// ─── Drag ─────────────────────────────────────────────────────────────────────
- (void)handlePan:(UIPanGestureRecognizer *)pan {
    CGPoint delta = [pan translationInView:self.superview];
    self.center = CGPointMake(self.center.x + delta.x, self.center.y + delta.y);
    [pan setTranslation:CGPointZero inView:self.superview];
}

@end


// ═══════════════════════════════════════════════════════════════════════════════
// MARK: — Floating Toggle Button + Injection
// ═══════════════════════════════════════════════════════════════════════════════

static ACModMenuView *gModMenu = nil;
static UIButton      *gToggleBtn = nil;

static void InjectModUI() {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{

        UIWindow *win = [UIApplication sharedApplication].keyWindow;
        if (!win) return;

        // ── Floating paw button ──
        gToggleBtn = [[UIButton alloc] initWithFrame:CGRectMake(win.bounds.size.width - 56, 80, 46, 46)];
        gToggleBtn.backgroundColor = [UIColor colorWithRed:0.04 green:0.06 blue:0.10 alpha:0.92];
        gToggleBtn.layer.cornerRadius = 23;
        gToggleBtn.layer.borderWidth  = 2;
        gToggleBtn.layer.borderColor  = [UIColor colorWithRed:0.4 green:1.0 blue:0.8 alpha:0.9].CGColor;
        gToggleBtn.layer.shadowColor  = [UIColor colorWithRed:0.4 green:1.0 blue:0.8 alpha:1.0].CGColor;
        gToggleBtn.layer.shadowRadius = 10;
        gToggleBtn.layer.shadowOpacity = 0.8;
        gToggleBtn.layer.shadowOffset  = CGSizeZero;
        [gToggleBtn setTitle:@"🐾" forState:UIControlStateNormal];
        gToggleBtn.titleLabel.font = [UIFont systemFontOfSize:22];
        [gToggleBtn addTarget:nil action:@selector(toggleMenu) forControlEvents:UIControlEventTouchUpInside];
        gToggleBtn.tag = 9999;
        [win addSubview:gToggleBtn];

        // ── Mod menu panel ──
        gModMenu = [[ACModMenuView alloc] initWithFrame:CGRectMake(
            win.bounds.size.width - 200, 134, 188, 244)];
        gModMenu.hidden = YES;
        gModMenu.tag = 9998;
        [win addSubview:gModMenu];

        // Wire toggle
        [gToggleBtn removeTarget:nil action:NULL forControlEvents:UIControlEventTouchUpInside];
        [gToggleBtn addTarget:gModMenu action:nil forControlEvents:UIControlEventTouchUpInside];

        // Use block tap
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:nil action:nil];
        [tap addTarget:^(UITapGestureRecognizer *t){
            BOOL isHidden = gModMenu.hidden;
            gModMenu.hidden = !isHidden;
            if (!isHidden) return;
            gModMenu.alpha = 0;
            gModMenu.transform = CGAffineTransformMakeScale(0.88, 0.88);
            [UIView animateWithDuration:0.25
                                  delay:0
                 usingSpringWithDamping:0.7
                  initialSpringVelocity:0.5
                                options:0
                             animations:^{
                gModMenu.alpha = 1.0;
                gModMenu.transform = CGAffineTransformIdentity;
            } completion:nil];
        } withObject:nil];
        [gToggleBtn addGestureRecognizer:tap];
    });
}

// ═══════════════════════════════════════════════════════════════════════════════
// MARK: — UIViewController Hook (entry point)
// ═══════════════════════════════════════════════════════════════════════════════

%hook UIViewController

- (void)viewDidAppear:(BOOL)animated {
    %orig;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ InjectModUI(); });
}

%end
