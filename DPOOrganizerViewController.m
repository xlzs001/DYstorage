

#import "DPOOrganizerViewController.h"
#import "DPOHarvester.h"
#import "DPOViews.h"
#import "DPOTheme.h"
#import "DPORuntime.h"
#import "DPOPackageResolver.h"
#import "DPODiagnostics.h"
#import "DPOLogViewController.h"
#import "DPOLogCenter.h"

#pragma mark - 搜索结果分组

@interface DPOResultSection : NSObject
@property (nonatomic, copy) NSString *title;
@property (nonatomic, strong) NSMutableArray<DPOFeature *> *features;
@end

@implementation DPOResultSection
- (instancetype)init {
    self = [super init];
    if (self) {
        _features = [NSMutableArray array];
    }
    return self;
}
@end

#pragma mark - “下次一定”毛玻璃弹窗

@interface DPONextTimeAlertController : UIViewController {
    UIView *_shadowHost;
}
@end

@implementation DPONextTimeAlertController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.14];
    self.view.opaque = NO;

    _shadowHost = [[UIView alloc] init];
    _shadowHost.translatesAutoresizingMaskIntoConstraints = NO;
    _shadowHost.backgroundColor = UIColor.clearColor;
    _shadowHost.layer.shadowColor = UIColor.blackColor.CGColor;
    _shadowHost.layer.shadowOpacity = 0.16;
    _shadowHost.layer.shadowRadius = 26.0;
    _shadowHost.layer.shadowOffset = CGSizeMake(0.0, 12.0);
    _shadowHost.userInteractionEnabled = NO;
    [self.view addSubview:_shadowHost];

    // 与收纳页卡片一致的浅色底，干净、不突兀
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.backgroundColor = [UIColor colorWithRed:0.975 green:0.976 blue:0.986 alpha:0.99];
    card.layer.cornerRadius = 26.0;
    card.layer.cornerCurve = kCACornerCurveContinuous;
    card.layer.borderWidth = 1.0;
    card.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.85].CGColor;
    card.clipsToBounds = YES;
    [_shadowHost addSubview:card];

    UILabel *title = [[UILabel alloc] init];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"下次一定";
    title.textAlignment = NSTextAlignmentCenter;
    title.textColor = [UIColor colorWithWhite:0.07 alpha:1.0];
    title.font = [UIFont systemFontOfSize:22.0 weight:UIFontWeightBold];
    [card addSubview:title];

    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    [button setTitle:@"OK" forState:UIControlStateNormal];
    button.titleLabel.font = [UIFont systemFontOfSize:17.0 weight:UIFontWeightSemibold];
    [button setTitleColor:[UIColor colorWithRed:0.0 green:0.48 blue:1.0 alpha:1.0]
                 forState:UIControlStateNormal];
    button.backgroundColor = UIColor.clearColor;
    button.layer.cornerRadius = 21.0;
    button.layer.cornerCurve = kCACornerCurveContinuous;
    [button addTarget:self action:@selector(dpo_dismiss)
     forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:button];

    [NSLayoutConstraint activateConstraints:@[
        [_shadowHost.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [_shadowHost.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [_shadowHost.widthAnchor constraintEqualToConstant:228.0],
        [_shadowHost.heightAnchor constraintEqualToConstant:138.0],
        [card.leadingAnchor constraintEqualToAnchor:_shadowHost.leadingAnchor],
        [card.trailingAnchor constraintEqualToAnchor:_shadowHost.trailingAnchor],
        [card.topAnchor constraintEqualToAnchor:_shadowHost.topAnchor],
        [card.bottomAnchor constraintEqualToAnchor:_shadowHost.bottomAnchor],
        [title.leadingAnchor constraintEqualToAnchor:card.leadingAnchor],
        [title.trailingAnchor constraintEqualToAnchor:card.trailingAnchor],
        [title.centerYAnchor constraintEqualToAnchor:card.topAnchor constant:44.0],
        [button.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:38.0],
        [button.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-38.0],
        [button.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-8.0],
        [button.heightAnchor constraintEqualToConstant:42.0],
    ]];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _shadowHost.layer.shadowPath =
        [UIBezierPath bezierPathWithRoundedRect:_shadowHost.bounds cornerRadius:26.0].CGPath;
}

- (void)dpo_dismiss {
    [self dismissViewControllerAnimated:YES completion:nil];
}
@end

#pragma mark - 背景粒子

@interface DPOParticleBackdropView : UIView
@end

@implementation DPOParticleBackdropView
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.userInteractionEnabled = NO;
        self.backgroundColor = UIColor.clearColor;
        self.clipsToBounds = YES;
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (self.layer.sublayers.count > 0) return;
    static const CGFloat seeds[26][5] = {
        {0.10,0.06,3.0,0.20,0.6},{0.70,0.03,4.0,0.16,2.4},{0.86,0.11,2.5,0.22,4.1},
        {0.16,0.17,4.5,0.13,1.2},{0.58,0.20,3.0,0.18,3.0},{0.93,0.24,3.5,0.15,5.0},
        {0.07,0.33,2.5,0.18,2.0},{0.25,0.40,5.0,0.10,0.4},{0.62,0.36,3.0,0.16,4.4},
        {0.92,0.43,2.5,0.20,1.6},{0.12,0.50,4.0,0.12,3.5},{0.48,0.54,2.5,0.18,0.9},
        {0.80,0.58,5.0,0.11,5.3},{0.20,0.64,3.0,0.16,2.8},{0.66,0.69,3.5,0.14,1.1},
        {0.95,0.73,2.5,0.18,4.0},{0.06,0.78,3.5,0.14,0.2},{0.38,0.82,4.0,0.12,3.8},
        {0.78,0.86,3.0,0.17,2.2},{0.15,0.91,2.5,0.20,5.1},{0.56,0.94,4.5,0.12,1.4},
        {0.90,0.96,3.0,0.16,3.2},{0.30,0.26,2.0,0.20,4.7},{0.74,0.47,2.0,0.18,0.8},
        {0.42,0.12,2.0,0.16,2.6},{0.84,0.34,2.0,0.18,4.9}
    };
    for (NSUInteger i = 0; i < 26; i++) {
        CGFloat x = seeds[i][0] * CGRectGetWidth(self.bounds);
        CGFloat y = seeds[i][1] * CGRectGetHeight(self.bounds);
        CGFloat size = seeds[i][2];
        CALayer *dot = [CALayer layer];
        dot.frame = CGRectMake(x, y, size, size);
        dot.cornerRadius = size / 2.0;
        dot.backgroundColor = [UIColor colorWithRed:0.43 green:0.68 blue:1.0
                                             alpha:seeds[i][3]].CGColor;
        dot.shadowColor = [UIColor colorWithRed:0.40 green:0.65 blue:1.0 alpha:1.0].CGColor;
        dot.shadowOpacity = 0.55;
        dot.shadowRadius = size * 1.4;
        dot.shadowOffset = CGSizeZero;
        dot.shadowPath = [UIBezierPath bezierPathWithOvalInRect:dot.bounds].CGPath;
        // 轻微上下浮动，幅度小、静态层，不占 CPU。
        CABasicAnimation *floatAnim = [CABasicAnimation animationWithKeyPath:@"transform.translation.y"];
        floatAnim.fromValue = @(-3.0);
        floatAnim.toValue = @(3.0);
        floatAnim.duration = 3.5 + seeds[i][4];
        floatAnim.autoreverses = YES;
        floatAnim.repeatCount = HUGE_VALF;
        floatAnim.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
        [dot addAnimation:floatAnim forKey:@"float"];
        [self.layer addSublayer:dot];
    }
}
@end

#pragma mark - 服务行

@interface DPOServiceCell : UITableViewCell
@property (nonatomic, strong) UIView *iconBackground;
@property (nonatomic, strong) UIImageView *iconView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIImageView *chevronView;
@property (nonatomic, strong) UIView *separator;
@end

@implementation DPOServiceCell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = DPOColorCard();
        self.contentView.backgroundColor = DPOColorCard();
        _iconBackground = [[UIView alloc] init];
        _iconBackground.translatesAutoresizingMaskIntoConstraints = NO;
        _iconBackground.layer.cornerRadius = 9.0;
        _iconBackground.layer.cornerCurve = kCACornerCurveContinuous;
        _iconBackground.clipsToBounds = YES;
        [self.contentView addSubview:_iconBackground];
        _iconView = [[UIImageView alloc] init];
        _iconView.translatesAutoresizingMaskIntoConstraints = NO;
        _iconView.contentMode = UIViewContentModeScaleAspectFit;
        _iconView.tintColor = UIColor.whiteColor;
        [_iconBackground addSubview:_iconView];
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _titleLabel.font = DPOFont(16.0, UIFontWeightMedium);
        _titleLabel.textColor = UIColor.labelColor;
        [self.contentView addSubview:_titleLabel];
        _chevronView = [[UIImageView alloc] initWithImage:
            [UIImage systemImageNamed:@"chevron.right"
                    withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:12.0
                                                                                         weight:UIImageSymbolWeightMedium]]];
        _chevronView.translatesAutoresizingMaskIntoConstraints = NO;
        _chevronView.tintColor = DPOColorTertiary();
        [self.contentView addSubview:_chevronView];
        _separator = [[UIView alloc] init];
        _separator.translatesAutoresizingMaskIntoConstraints = NO;
        _separator.backgroundColor = [DPOColorSeparator() colorWithAlphaComponent:0.35];
        [self.contentView addSubview:_separator];
        [NSLayoutConstraint activateConstraints:@[
            [_iconBackground.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
            [_iconBackground.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
            [_iconBackground.widthAnchor constraintEqualToConstant:32],
            [_iconBackground.heightAnchor constraintEqualToConstant:32],
            [_iconView.centerXAnchor constraintEqualToAnchor:_iconBackground.centerXAnchor],
            [_iconView.centerYAnchor constraintEqualToAnchor:_iconBackground.centerYAnchor],
            [_iconView.widthAnchor constraintEqualToConstant:18],
            [_iconView.heightAnchor constraintEqualToConstant:18],
            [_titleLabel.leadingAnchor constraintEqualToAnchor:_iconBackground.trailingAnchor constant:13],
            [_titleLabel.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
            [_titleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:_chevronView.leadingAnchor constant:-10],
            [_chevronView.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
            [_chevronView.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
            [_chevronView.widthAnchor constraintEqualToConstant:8],
            [_chevronView.heightAnchor constraintEqualToConstant:14],
            [_separator.leadingAnchor constraintEqualToAnchor:_titleLabel.leadingAnchor],
            [_separator.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor],
            [_separator.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor],
            [_separator.heightAnchor constraintEqualToConstant:0.5],
        ]];
    }
    return self;
}
- (void)configureTitle:(NSString *)title symbol:(NSString *)symbol colors:(NSArray<UIColor *> *)colors last:(BOOL)last {
    self.titleLabel.text = title;
    self.iconBackground.backgroundColor = colors.count > 1 ? colors[1] : DPOColorAccent();
    self.iconView.image = [UIImage systemImageNamed:symbol
                    withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:16.0
                                                                                         weight:UIImageSymbolWeightSemibold]];
    self.separator.hidden = last;
}
@end

@interface DPOOrganizerViewController () <UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate>

@property (nonatomic, weak) AWESettingBaseViewModel *viewModel;

@property (nonatomic, strong) UIView *heroCard;
@property (nonatomic, strong) CAGradientLayer *heroGradient;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *subtitleLabel;
@property (nonatomic, strong) DPOGlassCardView *searchContainer;
@property (nonatomic, strong) UIImageView *searchIcon;
@property (nonatomic, strong) UITextField *searchField;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) DPOEmptyView *emptyView;
@property (nonatomic, strong) UIView *listPanel;
@property (nonatomic, strong) UILabel *sectionLabel;
@property (nonatomic, strong) UILabel *versionLabel;

@property (nonatomic, copy) NSString *query;
@property (nonatomic, copy) NSArray<DPOResultSection *> *resultSections;

@property (nonatomic, copy) NSArray<DPOPluginGroup *> *groups;
@property (nonatomic, copy) NSArray<DPOPluginGroup *> *visibleGroups;
@property (nonatomic, copy) NSString *lastSignature;
@property (nonatomic, assign) BOOL didAnimateIn;

- (void)dpo_storeDidUpdate:(NSNotification *)notification;

@end

@implementation DPOOrganizerViewController

- (instancetype)initWithViewModel:(AWESettingBaseViewModel *)viewModel {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _viewModel = viewModel;
        _groups = @[];
        _visibleGroups = @[];
    }
    return self;
}

#pragma mark - 生命周期

- (void)viewDidLoad {
    [super viewDidLoad];

    
    self.view.backgroundColor = DPOPageBackgroundColor();
    [self dpo_setupGlassBackground];
    [self dpo_setupHeader];
    [self dpo_setupSearch];
    [self dpo_setupTableAndFooter];
    [self dpo_setupEmptyView];

    [self dpo_reloadGroupsForce:YES];

    NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
    [center addObserver:self
               selector:@selector(dpo_storeDidUpdate:)
                   name:DPOStoreDidUpdateNotification
                 object:nil];
    [center addObserver:self
               selector:@selector(dpo_storeDidUpdate:)
                   name:DPOPluginInfoDidUpdateNotification
                 object:nil];

    
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        [[DPOPackageResolver shared] prewarm];
    });
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)dpo_storeDidUpdate:(NSNotification *)notification {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self dpo_reloadGroupsForce:YES];
    });
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.navigationController.navigationBarHidden = YES;

    
    
    UIGestureRecognizer *popGesture = self.navigationController.interactivePopGestureRecognizer;
    popGesture.enabled = YES;

    
    [self dpo_reloadGroupsForce:NO];
}

- (BOOL)accessibilityPerformEscape {
    [self dpo_close];
    return YES;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    self.navigationController.navigationBarHidden = NO;

    // 返回设置页时，把临时借给插件回调使用的 controllerDelegate 还回去。
    // 只处理「自己正被弹出」的情况；打开插件子页面时不动，插件可能稍后才用。
    if (self.isMovingFromParentViewController || self.navigationController == nil) {
        UIViewController *below = nil;
        NSArray<UIViewController *> *stack = self.navigationController.viewControllers;
        for (UIViewController *candidate in stack.reverseObjectEnumerator) {
            if (candidate != self) {
                below = candidate;
                break;
            }
        }
        if (below == nil) below = self.presentingViewController;
        if (below != nil) {
            @try {
                id viewModel = [below valueForKey:@"viewModel"];
                if (viewModel != nil && [viewModel respondsToSelector:@selector(controllerDelegate)] &&
                    [viewModel respondsToSelector:@selector(setControllerDelegate:)] &&
                    [viewModel controllerDelegate] == self) {
                    [viewModel setControllerDelegate:below];
                }
            } @catch (__unused NSException *exception) {
            }
        }
    }
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
}

#pragma mark - 外观

- (UIButton *)dpo_makeCircleButtonWithSymbol:(NSString *)symbol action:(SEL)action {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.translatesAutoresizingMaskIntoConstraints = NO;

    UIImageSymbolConfiguration *config =
        [UIImageSymbolConfiguration configurationWithPointSize:13.0 weight:UIImageSymbolWeightMedium];
    [button setImage:[UIImage systemImageNamed:symbol withConfiguration:config]
            forState:UIControlStateNormal];
    button.tintColor = [UIColor.labelColor colorWithAlphaComponent:0.62];
    button.backgroundColor = UIColor.secondarySystemFillColor;   
    button.layer.cornerRadius = 12.0;
    button.layer.cornerCurve = kCACornerCurveContinuous;
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    [button.widthAnchor constraintEqualToConstant:24].active = YES;
    [button.heightAnchor constraintEqualToConstant:24].active = YES;
    return button;
}

- (void)dpo_setupHeader {
    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;

    _heroCard = [[UIView alloc] init];
    _heroCard.translatesAutoresizingMaskIntoConstraints = NO;
    _heroCard.backgroundColor = UIColor.clearColor;
    [self.view addSubview:_heroCard];

    _titleLabel = [[UILabel alloc] init];
    _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _titleLabel.text = @"DYstorage";
    _titleLabel.font = [UIFont systemFontOfSize:24.0 weight:UIFontWeightBold];
    _titleLabel.textColor = UIColor.labelColor;
    [_heroCard addSubview:_titleLabel];

    _subtitleLabel = [[UILabel alloc] init];
    _subtitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _subtitleLabel.font = DPOFont(13.0, UIFontWeightRegular);
    _subtitleLabel.textColor = DPOColorTertiary();
    [_heroCard addSubview:_subtitleLabel];

    [NSLayoutConstraint activateConstraints:@[
        [_heroCard.topAnchor constraintEqualToAnchor:safe.topAnchor constant:6],
        [_heroCard.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [_heroCard.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],
        [_heroCard.heightAnchor constraintEqualToConstant:64],

        [_titleLabel.leadingAnchor constraintEqualToAnchor:_heroCard.leadingAnchor],
        [_titleLabel.topAnchor constraintEqualToAnchor:_heroCard.topAnchor constant:2],
        [_titleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:_heroCard.trailingAnchor],

        [_subtitleLabel.leadingAnchor constraintEqualToAnchor:_titleLabel.leadingAnchor],
        [_subtitleLabel.topAnchor constraintEqualToAnchor:_titleLabel.bottomAnchor constant:3],
        [_subtitleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:_heroCard.trailingAnchor],
    ]];

    UITapGestureRecognizer *logTap =
        [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dpo_titleTapped)];
    _titleLabel.userInteractionEnabled = YES;
    [_titleLabel addGestureRecognizer:logTap];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (_heroGradient != nil) _heroGradient.frame = _heroCard.bounds;
}

- (void)dpo_setupSearch {
    _searchContainer = [[DPOGlassCardView alloc] initWithCornerRadius:12.0];
    _searchContainer.translatesAutoresizingMaskIntoConstraints = NO;
    _searchContainer.isAccessibilityElement = NO;
    [self.view addSubview:_searchContainer];

    UIImageSymbolConfiguration *iconConfig =
        [UIImageSymbolConfiguration configurationWithPointSize:16.0 weight:UIImageSymbolWeightMedium];
    _searchIcon = [[UIImageView alloc] initWithImage:
                       [UIImage systemImageNamed:@"magnifyingglass" withConfiguration:iconConfig]];
    _searchIcon.translatesAutoresizingMaskIntoConstraints = NO;
    _searchIcon.tintColor = DPOColorTertiary();
    _searchIcon.contentMode = UIViewContentModeScaleAspectFit;
    [_searchContainer.contentView addSubview:_searchIcon];

    _searchField = [[UITextField alloc] init];
    _searchField.translatesAutoresizingMaskIntoConstraints = NO;
    _searchField.font = DPOFont(15.5, UIFontWeightRegular);
    _searchField.textColor = UIColor.labelColor;
    _searchField.attributedPlaceholder =
        [[NSAttributedString alloc] initWithString:@"搜索插件与功能"
                                        attributes:@{ NSForegroundColorAttributeName: DPOColorTertiary() }];
    _searchField.textAlignment = NSTextAlignmentLeft;
    _searchField.clearButtonMode = UITextFieldViewModeWhileEditing;
    _searchField.returnKeyType = UIReturnKeySearch;
    _searchField.delegate = self;
    [_searchField addTarget:self
                     action:@selector(dpo_searchChanged:)
           forControlEvents:UIControlEventEditingChanged];
    [_searchContainer.contentView addSubview:_searchField];

    NSLayoutConstraint *searchWidth =
        [_searchContainer.widthAnchor constraintEqualToAnchor:self.view.widthAnchor constant:-32];
    searchWidth.priority = 999;

    [NSLayoutConstraint activateConstraints:@[
        [_searchContainer.topAnchor constraintEqualToAnchor:_heroCard.bottomAnchor constant:12],
        [_searchContainer.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [_searchContainer.trailingAnchor constraintLessThanOrEqualToAnchor:self.view.trailingAnchor constant:-16],
        [_searchContainer.widthAnchor constraintLessThanOrEqualToConstant:460],
        searchWidth,
        [_searchContainer.heightAnchor constraintEqualToConstant:44],

        [_searchIcon.leadingAnchor constraintEqualToAnchor:_searchContainer.contentView.leadingAnchor constant:14],
        [_searchIcon.centerYAnchor constraintEqualToAnchor:_searchContainer.contentView.centerYAnchor],
        [_searchIcon.widthAnchor constraintEqualToConstant:18],
        [_searchIcon.heightAnchor constraintEqualToConstant:18],

        [_searchField.leadingAnchor constraintEqualToAnchor:_searchIcon.trailingAnchor constant:8],
        [_searchField.trailingAnchor constraintEqualToAnchor:_searchContainer.contentView.trailingAnchor constant:-12],
        [_searchField.topAnchor constraintEqualToAnchor:_searchContainer.contentView.topAnchor],
        [_searchField.bottomAnchor constraintEqualToAnchor:_searchContainer.contentView.bottomAnchor],
    ]];
}

- (void)dpo_setupGlassBackground {
    self.view.backgroundColor = DPOPageBackgroundColor();
    DPOParticleBackdropView *backdrop = [[DPOParticleBackdropView alloc] initWithFrame:self.view.bounds];
    backdrop.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:backdrop];
    [NSLayoutConstraint activateConstraints:@[
        [backdrop.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [backdrop.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [backdrop.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [backdrop.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
    ]];
}

- (void)dpo_setupTableAndFooter {
    // 固定宽度圆角白卡：不使用 insetGrouped，避免 iOS 上出现横向偏移/可左右滑动。
    _sectionLabel = [[UILabel alloc] init];
    _sectionLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _sectionLabel.text = @"已收纳插件";
    _sectionLabel.font = DPOFont(13.0, UIFontWeightSemibold);
    _sectionLabel.textColor = DPOColorSecondary();
    [self.view addSubview:_sectionLabel];

    _listPanel = [[UIView alloc] init];
    _listPanel.translatesAutoresizingMaskIntoConstraints = NO;
    _listPanel.backgroundColor = DPOColorCard();
    _listPanel.layer.cornerRadius = 24.0;
    _listPanel.layer.cornerCurve = kCACornerCurveContinuous;
    _listPanel.clipsToBounds = YES;
    [self.view addSubview:_listPanel];

    _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    _tableView.translatesAutoresizingMaskIntoConstraints = NO;
    _tableView.dataSource = self;
    _tableView.delegate = self;
    _tableView.backgroundColor = DPOColorCard();
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableView.rowHeight = 60.0;
    _tableView.estimatedRowHeight = 60.0;
    _tableView.showsVerticalScrollIndicator = NO;
    _tableView.alwaysBounceHorizontal = NO;
    _tableView.directionalLockEnabled = YES;
    _tableView.sectionHeaderHeight = 0.01;
    _tableView.sectionFooterHeight = 0.01;
    if (@available(iOS 15.0, *)) {
        _tableView.sectionHeaderTopPadding = 0;
    }
    _tableView.contentInset = UIEdgeInsetsMake(0, 0, 0, 0);
    if (@available(iOS 11.0, *)) {
        _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }
    [_tableView registerClass:[DPOPluginGroupCell class] forCellReuseIdentifier:@"group"];
    [_tableView registerClass:[DPOFeatureCell class] forCellReuseIdentifier:@"feature"];
    [_tableView registerClass:[DPOResultCell class] forCellReuseIdentifier:@"result"];
    [_listPanel addSubview:_tableView];

    _versionLabel = [[UILabel alloc] init];
    _versionLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _versionLabel.textAlignment = NSTextAlignmentCenter;
    _versionLabel.font = DPOFontMonospaced(10.5, UIFontWeightRegular);
    _versionLabel.textColor = DPOColorTertiary();
    _versionLabel.text = [NSString stringWithFormat:@"v%@", DPOBuildVersion];
    [self.view addSubview:_versionLabel];

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [_sectionLabel.topAnchor constraintEqualToAnchor:_searchContainer.bottomAnchor constant:14],
        [_sectionLabel.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:30],
        [_sectionLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.view.trailingAnchor constant:-24],
        [_sectionLabel.heightAnchor constraintEqualToConstant:20],

        [_listPanel.topAnchor constraintEqualToAnchor:_sectionLabel.bottomAnchor constant:8],
        [_listPanel.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [_listPanel.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],
        [_listPanel.bottomAnchor constraintEqualToAnchor:_versionLabel.topAnchor constant:-12],

        [_tableView.topAnchor constraintEqualToAnchor:_listPanel.topAnchor],
        [_tableView.leadingAnchor constraintEqualToAnchor:_listPanel.leadingAnchor],
        [_tableView.trailingAnchor constraintEqualToAnchor:_listPanel.trailingAnchor],
        [_tableView.bottomAnchor constraintEqualToAnchor:_listPanel.bottomAnchor],

        [_versionLabel.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [_versionLabel.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor constant:-4],
    ]];
}

- (UIButton *)dpo_makeFooterButtonWithTitle:(NSString *)title action:(SEL)action {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    [button setTitle:title forState:UIControlStateNormal];
    button.titleLabel.font = DPOFont(10.0, UIFontWeightRegular);
    [button setTitleColor:DPOColorTertiary() forState:UIControlStateNormal];
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}

- (void)dpo_setupEmptyView {
    _emptyView = [[DPOEmptyView alloc] init];
    _emptyView.translatesAutoresizingMaskIntoConstraints = NO;
    _emptyView.hidden = YES;
    [self.view addSubview:_emptyView];

    [NSLayoutConstraint activateConstraints:@[
        [_emptyView.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [_emptyView.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor constant:-16],
        [_emptyView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:32],
        [_emptyView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-32],
    ]];
}

#pragma mark - 数据

- (NSString *)dpo_signatureForGroups:(NSArray<DPOPluginGroup *> *)groups {
    NSMutableString *signature = [NSMutableString string];
    for (DPOPluginGroup *group in groups) {
        [signature appendFormat:@"%@|%@|%lu|", group.name ?: @"", group.version ?: @"",
                              (unsigned long)group.deepFeatureCount];
        for (DPOFeature *feature in group.features) {
            [signature appendFormat:@"%@,%@;", feature.key ?: @"", feature.isSwitch ? (feature.isOn ? @"1" : @"0") : @"-"];
        }
    }
    return signature;
}

- (void)dpo_reloadGroupsForce:(BOOL)force {
    NSArray<DPOPluginGroup *> *groups = [DPOFeatureStore shared].groups ?: @[];
    NSString *signature = [self dpo_signatureForGroups:groups];

    if (!force && self.lastSignature != nil && [signature isEqualToString:self.lastSignature]) {
        return;   
    }

    self.lastSignature = signature;
    self.groups = groups;
    self.visibleGroups = [self dpo_deduplicatedGroups:groups];
    if ([self dpo_isSearching]) [self dpo_rebuildSearchResults];
    [self.tableView reloadData];
    [self dpo_updateEmptyState];
    [self dpo_updateSummary];
}

- (void)dpo_updateSummary {
    DPOFeatureStore *store = [DPOFeatureStore shared];
    
    if (store.pluginCount == 0) {
        self.subtitleLabel.text = [NSString stringWithFormat:@"v%@", DPOBuildVersion];
    } else {
        self.subtitleLabel.text = [NSString stringWithFormat:@"已收纳 %lu 个插件",
                                   (unsigned long)store.pluginCount];
    }
}

- (NSArray<DPOPluginGroup *> *)dpo_deduplicatedGroups:(NSArray<DPOPluginGroup *> *)groups {
    if (groups.count < 2) return groups;

    NSMutableArray<DPOPluginGroup *> *result = [NSMutableArray array];
    NSMutableDictionary<NSString *, NSNumber *> *indexByKey = [NSMutableDictionary dictionary];

    for (DPOPluginGroup *group in groups) {
        // 按「插件身份」（可执行文件）去重，而不是按显示名：两个插件可能重名，
        // 旧实现按名字去重会把另一个插件的功能整组丢掉。
        NSString *key = DPOPluginIdentity(group.imagePath);
        if (key.length == 0) {
            key = [[group.name stringByTrimmingCharactersInSet:
                        [NSCharacterSet whitespaceAndNewlineCharacterSet]] lowercaseString];
        }
        if (key.length == 0) {
            [result addObject:group];
            continue;
        }
        NSNumber *existing = indexByKey[key];
        if (existing == nil) {
            indexByKey[key] = @(result.count);
            [result addObject:group];
            continue;
        }

        // 同一个插件的两个路径：合并功能，而不是留一个丢一个。
        DPOPluginGroup *kept = result[existing.unsignedIntegerValue];
        NSMutableArray<DPOFeature *> *features = [kept.features mutableCopy] ?: [NSMutableArray array];
        NSMutableSet<NSString *> *seen = [NSMutableSet set];
        for (DPOFeature *feature in features) {
            if (feature.key.length > 0) [seen addObject:feature.key];
        }
        for (DPOFeature *feature in group.features) {
            if (feature.key.length > 0 && [seen containsObject:feature.key]) continue;
            if (feature.key.length > 0) [seen addObject:feature.key];
            [features addObject:feature];
        }

        DPOPluginGroup *merged = [[DPOPluginGroup alloc] init];
        merged.imagePath = kept.imagePath;
        merged.name = kept.name.length > 0 ? kept.name : group.name;
        merged.version = kept.version.length > 0 ? kept.version : group.version;
        merged.packageID = kept.packageID.length > 0 ? kept.packageID : group.packageID;
        merged.iconName = kept.iconName.length > 0 ? kept.iconName : group.iconName;
        merged.deepFeatureCount = MAX(kept.deepFeatureCount, group.deepFeatureCount);
        merged.features = features;
        result[existing.unsignedIntegerValue] = merged;
    }
    return result;
}

#pragma mark - 交互

- (void)dpo_close {
    if (self.navigationController.presentingViewController != nil &&
        self.navigationController.viewControllers.firstObject == self) {
        [self.navigationController dismissViewControllerAnimated:YES completion:nil];
        return;
    }
    if (self.navigationController != nil) {
        [self.navigationController popViewControllerAnimated:YES];
        return;
    }
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)dpo_titleTapped {
    // 连点五次进日志：刷新/导出/清空都在那一页，主界面不再放按钮。
    static NSInteger taps = 0;
    static NSTimeInterval lastTap = 0;
    NSTimeInterval now = [NSDate date].timeIntervalSince1970;
    if (now - lastTap > 3.0) taps = 0;
    lastTap = now;
    taps += 1;
    DPOLogEvent(@"TAP", @"标题点击 %ld/5", (long)taps);
    if (taps < 5) return;

    taps = 0;
    DPOHapticImpact(UIImpactFeedbackStyleMedium);
    [self dpo_showLog];
}

- (void)dpo_showDiagnostics {
    DPODiagnosticsViewController *controller = [[DPODiagnosticsViewController alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:controller];
    [self presentViewController:nav animated:YES completion:nil];
}

- (void)dpo_showLog {
    DPOLogViewController *controller = [[DPOLogViewController alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:controller];
    [self presentViewController:nav animated:YES completion:nil];
}

#pragma mark - 搜索（就地过滤，不跳页）

- (BOOL)dpo_isSearching {
    return self.query.length > 0;
}

- (void)dpo_searchChanged:(UITextField *)field {
    // 搜索不做实时过滤；用户输入并确认后再弹出提示。
    self.query = @"";
}

- (void)dpo_showNextTimeAlert {
    DPONextTimeAlertController *alert = [[DPONextTimeAlertController alloc] init];
    alert.modalPresentationStyle = UIModalPresentationOverFullScreen;
    alert.modalTransitionStyle = UIModalTransitionStyleCrossDissolve;
    [self presentViewController:alert animated:YES completion:nil];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    NSString *text = [textField.text stringByTrimmingCharactersInSet:
                         [NSCharacterSet whitespaceAndNewlineCharacterSet]] ?: @"";
    [textField resignFirstResponder];
    if (text.length == 0) return YES;
    textField.text = @"";
    self.query = @"";
    [self dpo_showNextTimeAlert];
    return YES;
}

- (void)dpo_rebuildSearchResults {
    if (![self dpo_isSearching]) {
        self.resultSections = @[];
        return;
    }

    // 插件名也参与搜索：有些插件的入口行标题跟卡片名不是一回事（甚至没有入口行），
    // 只搜功能标题就会漏。这里给每个命中的插件补一条「打开插件」的结果行。
    NSString *lowerQuery = [self.query lowercaseString];
    NSMutableArray<DPOFeature *> *corpus =
        [NSMutableArray arrayWithArray:[[DPOFeatureStore shared] allSearchableFeatures]];
    NSUInteger groupRows = 0;

    for (DPOPluginGroup *group in self.visibleGroups) {
        if (group.name.length == 0) continue;
        if (![[group.name lowercaseString] containsString:lowerQuery]) continue;

        DPOFeature *row = [[DPOFeature alloc] init];
        row.title = group.name;
        row.pluginName = group.name;
        row.pluginImage = group.imagePath;
        row.pluginVersion = group.version;
        row.isDeep = YES;                       // 只是借用「在插件设置页中打开」的副标题
        row.key = [NSString stringWithFormat:@"group|%@", group.imagePath ?: group.name];
        [row refreshSearchBlob];
        [corpus addObject:row];
        groupRows += 1;
    }

    NSArray<DPOFeature *> *raw = DPOSearchFeatures(corpus, self.query);

    // 只认「标题命中」：DPOSearchFeatures 还会按副标题/分组名/插件名打分，
    // 结果就是搜「移除」会带出一堆标题里根本没这两个字的行。这里再收一次。
    NSMutableArray<DPOFeature *> *hits = [NSMutableArray array];
    NSString *needle = [self.query lowercaseString];
    for (DPOFeature *feature in raw) {
        NSString *title = [feature.title lowercaseString] ?: @"";
        if (title.length == 0) continue;
        if ([title containsString:needle]) {
            [hits addObject:feature];
            continue;
        }
        // 英文/拼音首字母：输入 ys 也能命中「隐私」
        NSString *initials = [[DPOPinyinInitials(feature.title) lowercaseString] copy];
        if (initials.length > 0 && [initials hasPrefix:needle]) {
            [hits addObject:feature];
        }
    }
    NSMutableArray<DPOResultSection *> *sections = [NSMutableArray array];
    NSMutableDictionary<NSString *, DPOResultSection *> *byPlugin = [NSMutableDictionary dictionary];

    for (DPOFeature *feature in hits) {
        NSString *pluginKey = feature.pluginImage.length > 0 ? feature.pluginImage : (feature.pluginName ?: @"");
        NSString *sectionPart = feature.sectionTitle ?: @"";
        NSString *key = [NSString stringWithFormat:@"%@|%@", pluginKey, sectionPart];
        DPOResultSection *section = byPlugin[key];
        if (section == nil) {
            section = [[DPOResultSection alloc] init];
            NSString *pluginName = [self dpo_displayNameForFeature:feature];
            section.title = sectionPart.length > 0
                                ? [NSString stringWithFormat:@"%@ - %@", pluginName, sectionPart]
                                : pluginName;
            byPlugin[key] = section;
            [sections addObject:section];
        }
        [section.features addObject:feature];
    }
    self.resultSections = sections;
    DPOFeatureStore *store = [DPOFeatureStore shared];
    DPOLogEvent(@"SEARCH", @"kw=%@ 命中=%lu(初筛%lu) 分组=%lu 插件行=%lu | 语料 活=%lu 深=%lu 静=%lu",
                self.query, (unsigned long)hits.count, (unsigned long)raw.count,
                (unsigned long)sections.count,
                (unsigned long)groupRows,
                (unsigned long)store.featureCount, (unsigned long)store.deepCount,
                (unsigned long)store.staticCount);
}

- (NSString *)dpo_locationTextForFeature:(DPOFeature *)feature {
    NSMutableArray<NSString *> *parts = [NSMutableArray array];

    NSString *pluginName = [self dpo_displayNameForFeature:feature];
    if (pluginName.length > 0) [parts addObject:pluginName];

    // locatorTrail 的最后一段是这一行自己，前面几段才是「二级 / 三级页面」
    NSArray<NSString *> *trail = feature.locatorTrail;
    for (NSUInteger index = 0; index + 1 < trail.count; index++) {
        NSString *step = trail[index];
        if (![step isKindOfClass:[NSString class]] || step.length == 0) continue;
        if (parts.lastObject != nil && [parts.lastObject isEqualToString:step]) continue;
        [parts addObject:step];
        if (parts.count >= 3) break;
    }

    if (parts.count == 1 && feature.sectionTitle.length > 0) {
        [parts addObject:feature.sectionTitle];
    }
    if (parts.count == 1) [parts addObject:@"插件设置"];

    return [parts componentsJoinedByString:@" › "];
}

- (NSString *)dpo_displayNameForFeature:(DPOFeature *)feature {
    if (feature.pluginName.length > 0) return feature.pluginName;
    NSString *name = feature.pluginImage.lastPathComponent.stringByDeletingPathExtension;
    return name.length > 0 ? name : @"其他插件";
}

- (void)dpo_updateEmptyState {
    if ([self dpo_isSearching]) {
        self.sectionLabel.hidden = YES;
        BOOL hasHits = self.resultSections.count > 0;
        self.emptyView.hidden = hasHits;
        self.tableView.hidden = !hasHits;
        if (hasHits) return;

        [self.emptyView configureWithSymbol:@"questionmark.circle"
                                      title:[NSString stringWithFormat:@"没有找到「%@」", self.query]
                                   subtitle:@"换个更短的关键词；插件内部功能需要先打开过对应插件页。"];
        [self.emptyView setActionTitle:nil];
        self.emptyView.onAction = nil;
        return;
    }

    self.tableView.hidden = NO;
    BOOL empty = (self.visibleGroups.count == 0);
    self.sectionLabel.hidden = empty;
    self.emptyView.hidden = !empty;
    if (!empty) return;

    [self.emptyView configureWithSymbol:@"shippingbox"
                                  title:@"还没有收纳到插件"
                               subtitle:@"安装第三方插件后，重新打开抖音设置页即可自动出现"];
    __weak typeof(self) weakSelf = self;
    [self.emptyView setActionTitle:@"查看诊断"];
    self.emptyView.onAction = ^{
        [weakSelf dpo_showDiagnostics];
    };
}

#pragma mark - 表格

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if ([self dpo_isSearching]) return (NSInteger)self.resultSections.count;
    return 1;
}

- (DPOPluginGroup *)dpo_groupAtRow:(NSInteger)row {
    if (row < 0 || (NSUInteger)row >= self.visibleGroups.count) return nil;
    return self.visibleGroups[(NSUInteger)row];
}

- (DPOPluginGroup *)dpo_groupInSection:(NSInteger)section {
    if (section < 0 || (NSUInteger)section >= self.visibleGroups.count) return nil;
    return self.visibleGroups[(NSUInteger)section];
}

- (DPOFeature *)dpo_featureAtIndexPath:(NSIndexPath *)indexPath {
    if (![self dpo_isSearching]) return nil;
    if (indexPath.section < 0 || (NSUInteger)indexPath.section >= self.resultSections.count) return nil;
    NSArray<DPOFeature *> *features = self.resultSections[(NSUInteger)indexPath.section].features;
    if (indexPath.row < 0 || (NSUInteger)indexPath.row >= features.count) return nil;
    return features[(NSUInteger)indexPath.row];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if ([self dpo_isSearching]) {
        if (section < 0 || (NSUInteger)section >= self.resultSections.count) return 0;
        return (NSInteger)self.resultSections[(NSUInteger)section].features.count;
    }
    return (NSInteger)self.visibleGroups.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self dpo_isSearching] ? 64.0 : 60.0;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 6.0;
}

- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    UIView *view = [[UIView alloc] init];
    view.backgroundColor = UIColor.clearColor;
    return view;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return [self dpo_isSearching] ? 30.0 : 0.01;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (![self dpo_isSearching]) return nil;
    if (section < 0 || (NSUInteger)section >= self.resultSections.count) return nil;
    return self.resultSections[(NSUInteger)section].title;
}

- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view
       forSection:(NSInteger)section {
    if (![view isKindOfClass:[UITableViewHeaderFooterView class]]) return;
    UITableViewHeaderFooterView *header = (UITableViewHeaderFooterView *)view;
    header.textLabel.font = DPOFont(13.0, UIFontWeightSemibold);
    header.textLabel.textColor = DPOColorSecondary();
    header.contentView.backgroundColor = UIColor.clearColor;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if ([self dpo_isSearching]) {
        DPOResultCell *cell = [tableView dequeueReusableCellWithIdentifier:@"result"
                                                              forIndexPath:indexPath];
        DPOFeature *feature = [self dpo_featureAtIndexPath:indexPath];
        if (feature == nil) return cell;

        NSInteger rows = [tableView numberOfRowsInSection:indexPath.section];
        [cell configureTitle:feature.title
                    location:[self dpo_locationTextForFeature:feature]
                  pluginName:[self dpo_displayNameForFeature:feature]
                       query:self.query
                  firstInSet:(indexPath.row == 0)
                   lastInSet:(indexPath.row == rows - 1)];
        return cell;
    }

    DPOPluginGroup *group = [self dpo_groupAtRow:indexPath.row];
    if (group == nil) {
        return [tableView dequeueReusableCellWithIdentifier:@"group" forIndexPath:indexPath];
    }

    DPOPluginGroupCell *cell = [tableView dequeueReusableCellWithIdentifier:@"group" forIndexPath:indexPath];
    __weak typeof(self) weakSelf = self;
    [cell configureWithGroup:group expanded:NO];
    cell.onOpen = ^{
        __strong typeof(weakSelf) self = weakSelf;
        [self dpo_openPluginGroup:group];
    };
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    if ([self dpo_isSearching]) {
        DPOFeature *feature = [self dpo_featureAtIndexPath:indexPath];
        if (feature == nil) return;
        DPOHapticImpact(UIImpactFeedbackStyleLight);
        [self.searchField resignFirstResponder];

        // 「插件名」这条结果：直接打开该插件的设置页，不走定位。
        if ([feature.key hasPrefix:@"group|"]) {
            for (DPOPluginGroup *group in self.visibleGroups) {
                if (![group.imagePath isEqualToString:feature.pluginImage]) continue;
                [self dpo_openPluginGroup:group];
                return;
            }
        }

        [DPOHarvester locateFeature:feature from:self];
        return;
    }

    DPOPluginGroup *group = [self dpo_groupAtRow:indexPath.row];
    if (group == nil) return;

    DPOHapticImpact(UIImpactFeedbackStyleLight);
    [self dpo_openPluginGroup:group];
}

- (void)dpo_openPluginGroup:(DPOPluginGroup *)group {
    if (group == nil) return;

    DPOFeature *target = nil;
    for (DPOFeature *feature in group.features) {
        if (feature.isSwitch || feature.item == nil) continue;
        if (feature.item.cellTappedBlock == nil) continue;
        target = feature;
        break;
    }
    DPOHapticImpact(UIImpactFeedbackStyleLight);

    if (target != nil) {
        [DPOHarvester activateFeature:target from:self];
        return;
    }
    if ([DPOHarvester openPluginSettingsPageForImage:group.imagePath from:self]) return;

    [DPOToast show:[NSString stringWithFormat:@"%@ 没有可打开的设置页", group.name]];
}

#pragma mark - 动画

- (void)dpo_animateVisibleCells {
    NSArray<UITableViewCell *> *cells = self.tableView.visibleCells;
    for (NSUInteger index = 0; index < cells.count; index++) {
        UITableViewCell *cell = cells[index];
        cell.alpha = 0.0;
        cell.transform = CGAffineTransformMakeTranslation(0, 10);
        [UIView animateWithDuration:0.36
                              delay:0.02 * index
                            options:UIViewAnimationOptionCurveEaseOut
                         animations:^{
            cell.alpha = 1.0;
            cell.transform = CGAffineTransformIdentity;
        } completion:nil];
    }
}

@end
