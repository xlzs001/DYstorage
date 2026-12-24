

#import "DPOViews.h"
#import "DPOTheme.h"
#import "DPORuntime.h"

#pragma mark - DPOGlassCardView

@interface DPOGlassCardView ()
@property (nonatomic, strong) UIView *outputView;
@property (nonatomic, assign) CGFloat cornerRadius;
@end

static NSString *DPODisplayVersion(NSString *version) {
    if (![version isKindOfClass:[NSString class]]) return @"";
    NSString *text = [version stringByTrimmingCharactersInSet:
                          [NSCharacterSet whitespaceAndNewlineCharacterSet]];
    while (text.length > 1 && ([text hasPrefix:@"v"] || [text hasPrefix:@"V"])) {
        text = [text substringFromIndex:1];
    }
    return text;
}

@implementation DPOGlassCardView

- (instancetype)initWithCornerRadius:(CGFloat)cornerRadius {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _cornerRadius = cornerRadius;
        self.backgroundColor = DPOColorCard();
        self.layer.cornerRadius = cornerRadius;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.layer.borderWidth = 0.6;
        self.layer.borderColor = DPOGlassBorderColor().CGColor;
        self.layer.masksToBounds = YES;

        _outputView = [[UIView alloc] init];
        _outputView.translatesAutoresizingMaskIntoConstraints = NO;
        _outputView.backgroundColor = UIColor.clearColor;
        [self addSubview:_outputView];
        [NSLayoutConstraint activateConstraints:@[
            [_outputView.topAnchor constraintEqualToAnchor:self.topAnchor],
            [_outputView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [_outputView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [_outputView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
        ]];
        [self setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisVertical];
    }
    return self;
}

- (UIView *)contentView {
    return self.outputView;
}

- (void)traitCollectionDidChange:(UITraitCollection *)previousTraitCollection {
    [super traitCollectionDidChange:previousTraitCollection];
    if (@available(iOS 13.0, *)) {
        if (![self.traitCollection hasDifferentColorAppearanceComparedToTraitCollection:previousTraitCollection]) return;
    }
    self.layer.borderColor = DPOGlassBorderColor().CGColor;
    self.backgroundColor = self.tintHighlighted ? [UIColor.labelColor colorWithAlphaComponent:0.05]
                                                 : DPOColorCard();
}

- (void)setTintHighlighted:(BOOL)highlighted {
    _tintHighlighted = highlighted;
    self.backgroundColor = highlighted ? [UIColor.labelColor colorWithAlphaComponent:0.05]
                                       : DPOColorCard();
}

@end

#pragma mark - DPOBackgroundView

@implementation DPOBackgroundView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.userInteractionEnabled = NO;
        self.backgroundColor = DPOPageBackgroundColor();
    }
    return self;
}

@end

#pragma mark - DPOFeatureCell

@interface DPOFeatureCell ()
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *subtitleLabel;
@property (nonatomic, strong) UIStackView *stackView;
@property (nonatomic, strong) UISwitch *switchView;
@property (nonatomic, strong) UIImageView *chevronView;
@property (nonatomic, strong) NSLayoutConstraint *trailingToChevron;
@property (nonatomic, strong) NSLayoutConstraint *trailingToSwitch;
@property (nonatomic, strong) UIView *separator;
@end

@implementation DPOFeatureCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = DPOColorCard();
        self.contentView.backgroundColor = DPOColorCard();
        [self dpo_setup];
    }
    return self;
}

- (void)dpo_setup {
    _titleLabel = [[UILabel alloc] init];
    _titleLabel.numberOfLines = 0;
    _titleLabel.font = DPOFont(16, UIFontWeightSemibold);
    _titleLabel.textColor = UIColor.labelColor;

    _subtitleLabel = [[UILabel alloc] init];
    _subtitleLabel.numberOfLines = 2;
    _subtitleLabel.font = DPOFont(12, UIFontWeightRegular);
    _subtitleLabel.textColor = DPOColorSecondary();

    _stackView = [[UIStackView alloc] initWithArrangedSubviews:@[ _titleLabel, _subtitleLabel ]];
    _stackView.axis = UILayoutConstraintAxisVertical;
    _stackView.alignment = UIStackViewAlignmentFill;
    _stackView.spacing = 2.0;
    _stackView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:_stackView];

    _chevronView = [[UIImageView alloc] initWithImage:
        [UIImage systemImageNamed:@"chevron.right"
                withConfiguration:[UIImageSymbolConfiguration
                                     configurationWithPointSize:12.0
                                     weight:UIImageSymbolWeightMedium]]];
    _chevronView.tintColor = DPOColorTertiary();
    _chevronView.contentMode = UIViewContentModeScaleAspectFit;
    _chevronView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:_chevronView];

    _switchView = [[UISwitch alloc] init];
    _switchView.onTintColor = DPOColorAccent();
    _switchView.translatesAutoresizingMaskIntoConstraints = NO;
    [_switchView addTarget:self action:@selector(dpo_switchChanged)
          forControlEvents:UIControlEventValueChanged];
    [self.contentView addSubview:_switchView];

    _separator = [[UIView alloc] init];
    _separator.translatesAutoresizingMaskIntoConstraints = NO;
    _separator.backgroundColor = [DPOColorSeparator() colorWithAlphaComponent:0.12];
    [self.contentView addSubview:_separator];

    _trailingToChevron = [_stackView.trailingAnchor constraintLessThanOrEqualToAnchor:_chevronView.leadingAnchor
                                                                            constant:-10];
    _trailingToSwitch = [_stackView.trailingAnchor constraintLessThanOrEqualToAnchor:_switchView.leadingAnchor
                                                                           constant:-10];
    _trailingToChevron.active = YES;

    [NSLayoutConstraint activateConstraints:@[
        [_stackView.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:11],
        [_stackView.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-11],
        [_stackView.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],

        [_chevronView.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
        [_chevronView.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
        [_chevronView.widthAnchor constraintEqualToConstant:8],
        [_chevronView.heightAnchor constraintEqualToConstant:14],

        [_switchView.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
        [_switchView.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],

        [_separator.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
        [_separator.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor],
        [_separator.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor],
        [_separator.heightAnchor constraintEqualToConstant:0.5],
    ]];
}

- (void)prepareForReuse {
    [super prepareForReuse];
    self.onSwitchChange = nil;
    self.subtitleLabel.hidden = YES;
    self.accessoryType = UITableViewCellAccessoryNone;
}

- (void)configureWithFeature:(DPOFeature *)feature
             showsPluginName:(BOOL)showsPluginName
                       query:(NSString *)query {
    if (feature == nil) return;

    NSMutableAttributedString *title = [[NSMutableAttributedString alloc] initWithString:feature.title ?: @""];
    [title addAttributes:@{
        NSFontAttributeName: DPOFont(16, UIFontWeightSemibold),
        NSForegroundColorAttributeName: UIColor.labelColor,
    } range:NSMakeRange(0, title.length)];

    NSRange match = DPOMatchRangeInString(feature.title, query);
    if (match.location != NSNotFound) {
        [title addAttributes:@{
            NSFontAttributeName: DPOFont(16, UIFontWeightBold),
            NSForegroundColorAttributeName: DPOColorAccent(),
        } range:match];
    }
    self.titleLabel.attributedText = title;

    NSString *subtitle = feature.subtitle;
    NSString *pluginDesc = feature.pluginName;
    if (feature.pluginVersion.length > 0 && feature.pluginName.length > 0) {
        pluginDesc = [NSString stringWithFormat:@"%@ v%@", feature.pluginName, feature.pluginVersion];
    }

    if (feature.isDeep || feature.item == nil) {
        subtitle = (showsPluginName && pluginDesc.length > 0)
                       ? [NSString stringWithFormat:@"%@ · 在插件设置页中打开", pluginDesc]
                       : @"在插件设置页中打开";
    } else if (showsPluginName && feature.pluginName.length > 0) {
        subtitle = subtitle.length > 0
                       ? [NSString stringWithFormat:@"%@ · %@", pluginDesc, subtitle]
                       : pluginDesc;
    }
    self.subtitleLabel.text = subtitle;
    self.subtitleLabel.hidden = (subtitle.length == 0);

    BOOL showsSwitch = feature.isSwitch && !feature.isDeep && feature.item != nil;
    self.switchView.hidden = !showsSwitch;
    self.chevronView.hidden = showsSwitch;
    // 点击插件行时不显示选中高亮/分割效果
    self.selectionStyle = UITableViewCellSelectionStyleNone;

    self.trailingToChevron.active = !showsSwitch;
    self.trailingToSwitch.active = showsSwitch;

    if (showsSwitch) {
        self.switchView.on = feature.isOn;
    }
}

- (void)dpo_switchChanged {
    if (self.onSwitchChange) self.onSwitchChange(self.switchView.isOn);
}

@end

#pragma mark - DPOPluginHeaderView

@interface DPOPluginHeaderView ()
@property (nonatomic, strong) UIView *avatarView;
@property (nonatomic, strong) CAGradientLayer *gradientLayer;
@property (nonatomic, strong) UILabel *initialLabel;
@property (nonatomic, strong) UILabel *nameLabel;
@property (nonatomic, strong) UIView *versionPill;
@property (nonatomic, strong) UILabel *versionLabel;
@property (nonatomic, strong) UILabel *countLabel;
@end

@implementation DPOPluginHeaderView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        [self dpo_setup];
    }
    return self;
}

- (void)dpo_setup {
    _avatarView = [[UIView alloc] init];
    _avatarView.translatesAutoresizingMaskIntoConstraints = NO;
    _avatarView.layer.cornerRadius = 11.0;
    _avatarView.layer.cornerCurve = kCACornerCurveContinuous;
    _avatarView.clipsToBounds = YES;
    [self addSubview:_avatarView];

    _gradientLayer = [CAGradientLayer layer];
    _gradientLayer.startPoint = CGPointMake(0, 0);
    _gradientLayer.endPoint = CGPointMake(1, 1);
    [_avatarView.layer addSublayer:_gradientLayer];

    _initialLabel = [[UILabel alloc] init];
    _initialLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _initialLabel.font = DPOFont(17, UIFontWeightSemibold);
    _initialLabel.textColor = UIColor.whiteColor;
    _initialLabel.textAlignment = NSTextAlignmentCenter;
    [_avatarView addSubview:_initialLabel];

    _nameLabel = [[UILabel alloc] init];
    _nameLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _nameLabel.font = DPOFont(15, UIFontWeightSemibold);
    _nameLabel.textColor = UIColor.labelColor;
    [self addSubview:_nameLabel];

    _versionPill = [[UIView alloc] init];
    _versionPill.translatesAutoresizingMaskIntoConstraints = NO;
    _versionPill.layer.cornerRadius = 7.0;
    _versionPill.layer.cornerCurve = kCACornerCurveContinuous;
    [self addSubview:_versionPill];

    _versionLabel = [[UILabel alloc] init];
    _versionLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _versionLabel.font = DPOFontMonospaced(10.5, UIFontWeightMedium);
    [_versionPill addSubview:_versionLabel];

    _countLabel = [[UILabel alloc] init];
    _countLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _countLabel.font = DPOFont(12, UIFontWeightRegular);
    _countLabel.textColor = DPOColorTertiary();
    _countLabel.textAlignment = NSTextAlignmentRight;
    [self addSubview:_countLabel];

    [NSLayoutConstraint activateConstraints:@[
        [_avatarView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:20],
        [_avatarView.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [_avatarView.widthAnchor constraintEqualToConstant:36],
        [_avatarView.heightAnchor constraintEqualToConstant:36],

        [_initialLabel.centerXAnchor constraintEqualToAnchor:_avatarView.centerXAnchor],
        [_initialLabel.centerYAnchor constraintEqualToAnchor:_avatarView.centerYAnchor],

        [_nameLabel.leadingAnchor constraintEqualToAnchor:_avatarView.trailingAnchor constant:11],
        [_nameLabel.topAnchor constraintEqualToAnchor:self.topAnchor constant:9],
        [_nameLabel.trailingAnchor constraintLessThanOrEqualToAnchor:_countLabel.leadingAnchor constant:-8],

        [_versionPill.leadingAnchor constraintEqualToAnchor:_nameLabel.leadingAnchor],
        [_versionPill.topAnchor constraintEqualToAnchor:_nameLabel.bottomAnchor constant:2],
        [_versionPill.heightAnchor constraintEqualToConstant:17],
        [_versionPill.bottomAnchor constraintLessThanOrEqualToAnchor:self.bottomAnchor constant:-6],

        [_versionLabel.leadingAnchor constraintEqualToAnchor:_versionPill.leadingAnchor constant:6],
        [_versionLabel.trailingAnchor constraintEqualToAnchor:_versionPill.trailingAnchor constant:-6],
        [_versionLabel.centerYAnchor constraintEqualToAnchor:_versionPill.centerYAnchor],

        [_countLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-20],
        [_countLabel.centerYAnchor constraintEqualToAnchor:_nameLabel.centerYAnchor],
    ]];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _gradientLayer.frame = _avatarView.bounds;
}

- (void)configureWithGroup:(DPOPluginGroup *)group {
    if (group == nil) return;

    NSString *name = group.name.length > 0 ? group.name : @"未知插件";
    _nameLabel.text = name;

    NSString *initial = @"?";
    if (name.length > 0) {
        // 用 composed character sequence 取首字，避免 emoji / 组合字符被截成半个代理对。
        NSRange firstRange = [name rangeOfComposedCharacterSequenceAtIndex:0];
        initial = [[name substringWithRange:firstRange] uppercaseString];
    }
    _initialLabel.text = initial;

    NSArray<UIColor *> *colors = DPOAvatarColors((NSInteger)(labs((long)[group.imagePath hash]) % 6));
    _gradientLayer.colors = @[ (id)(colors.firstObject ?: DPOColorAccent()).CGColor,
                               (id)(colors.lastObject ?: DPOColorAccent()).CGColor ];

    NSString *cleanVersion = DPODisplayVersion(group.version);
    BOOL hasVersion = cleanVersion.length > 0;
    _versionLabel.text = hasVersion ? [NSString stringWithFormat:@"v%@", cleanVersion] : @"版本未知";
    _versionLabel.textColor = hasVersion ? DPOColorAccent() : DPOColorTertiary();
    _versionPill.backgroundColor = hasVersion ? DPOColorAccentSoft()
                                              : [UIColor tertiarySystemFillColor];

    _countLabel.text = [NSString stringWithFormat:@"%lu 项", (unsigned long)group.features.count];
}

@end

#pragma mark - DPOEmptyView

@interface DPOEmptyView ()
@property (nonatomic, strong) UIImageView *iconView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *subtitleLabel;
@property (nonatomic, strong) UIButton *actionButton;
@end

@implementation DPOEmptyView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _iconView = [[UIImageView alloc] init];
        _iconView.tintColor = DPOColorTertiary();
        _iconView.contentMode = UIViewContentModeScaleAspectFit;

        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = DPOFont(13.0, UIFontWeightMedium);
        _titleLabel.textColor = DPOColorSecondary();
        _titleLabel.textAlignment = NSTextAlignmentCenter;

        _subtitleLabel = [[UILabel alloc] init];
        _subtitleLabel.font = DPOFont(11.0, UIFontWeightRegular);
        _subtitleLabel.textColor = DPOColorTertiary();
        _subtitleLabel.textAlignment = NSTextAlignmentCenter;
        _subtitleLabel.numberOfLines = 0;

        _actionButton = [UIButton buttonWithType:UIButtonTypeSystem];
        _actionButton.hidden = YES;
        _actionButton.titleLabel.font = DPOFont(11.0, UIFontWeightMedium);
        [_actionButton setTitleColor:DPOColorAccent() forState:UIControlStateNormal];
        _actionButton.backgroundColor = DPOColorAccentSoft();
        _actionButton.layer.cornerRadius = 12.0;
        _actionButton.layer.cornerCurve = kCACornerCurveContinuous;
        [_actionButton addTarget:self action:@selector(dpo_actionTapped)
                forControlEvents:UIControlEventTouchUpInside];
        [_actionButton.widthAnchor constraintGreaterThanOrEqualToConstant:84].active = YES;
        [_actionButton.heightAnchor constraintEqualToConstant:24].active = YES;

        UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:
                                  @[ _iconView, _titleLabel, _subtitleLabel, _actionButton ]];
        stack.axis = UILayoutConstraintAxisVertical;
        stack.alignment = UIStackViewAlignmentCenter;
        stack.spacing = 10;
        [stack setCustomSpacing:14 afterView:_subtitleLabel];
        stack.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:stack];

        [NSLayoutConstraint activateConstraints:@[
            [stack.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
            [stack.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [stack.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.leadingAnchor constant:32],
            [stack.trailingAnchor constraintLessThanOrEqualToAnchor:self.trailingAnchor constant:-32],
            [_iconView.widthAnchor constraintEqualToConstant:32],
            [_iconView.heightAnchor constraintEqualToConstant:32],
        ]];
    }
    return self;
}

- (void)configureWithSymbol:(NSString *)symbol title:(NSString *)title subtitle:(NSString *)subtitle {
    _iconView.image = [UIImage systemImageNamed:symbol ?: @"tray"];
    _titleLabel.text = title;
    _subtitleLabel.text = subtitle;
}

- (void)setActionTitle:(NSString *)title {
    _actionButton.hidden = (title.length == 0);
    [_actionButton setTitle:title forState:UIControlStateNormal];
}

- (void)dpo_actionTapped {
    if (self.onAction) self.onAction();
}

@end

#pragma mark - DPOToast

static __weak UIView *DPOCurrentToast = nil;

@implementation DPOToast

+ (void)show:(NSString *)message {
    if (message.length == 0) return;

    DPORunOnMain(^{
        UIWindow *window = DPOKeyWindow();
        if (window == nil) return;

        [DPOCurrentToast removeFromSuperview];

        UIView *pill = [[UIView alloc] init];
        pill.translatesAutoresizingMaskIntoConstraints = NO;
        pill.backgroundColor = UIColor.clearColor;
        pill.layer.shadowColor = UIColor.blackColor.CGColor;
        pill.layer.shadowOpacity = 0.22;
        pill.layer.shadowRadius = 16.0;
        pill.layer.shadowOffset = CGSizeMake(0, 6);
        pill.userInteractionEnabled = NO;
        pill.alpha = 0;
        pill.transform = CGAffineTransformMakeScale(0.94, 0.94);

        UIVisualEffectView *blur = [[UIVisualEffectView alloc]
            initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterialDark]];
        blur.translatesAutoresizingMaskIntoConstraints = NO;
        blur.layer.cornerRadius = 18;
        blur.layer.cornerCurve = kCACornerCurveContinuous;
        blur.clipsToBounds = YES;
        blur.layer.borderWidth = 0.8;
        blur.layer.borderColor = [UIColor.whiteColor colorWithAlphaComponent:0.16].CGColor;
        [pill addSubview:blur];

        UIView *tint = [[UIView alloc] init];
        tint.translatesAutoresizingMaskIntoConstraints = NO;
        tint.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.48];
        tint.userInteractionEnabled = NO;
        [blur.contentView addSubview:tint];

        UILabel *label = [[UILabel alloc] init];
        label.translatesAutoresizingMaskIntoConstraints = NO;
        label.text = message;
        label.font = DPOFont(13, UIFontWeightMedium);
        label.textColor = UIColor.whiteColor;
        label.numberOfLines = 0;
        label.textAlignment = NSTextAlignmentCenter;
        [blur.contentView addSubview:label];

        [window addSubview:pill];
        DPOCurrentToast = pill;

        [NSLayoutConstraint activateConstraints:@[
            [blur.topAnchor constraintEqualToAnchor:pill.topAnchor],
            [blur.bottomAnchor constraintEqualToAnchor:pill.bottomAnchor],
            [blur.leadingAnchor constraintEqualToAnchor:pill.leadingAnchor],
            [blur.trailingAnchor constraintEqualToAnchor:pill.trailingAnchor],

            [tint.topAnchor constraintEqualToAnchor:blur.contentView.topAnchor],
            [tint.bottomAnchor constraintEqualToAnchor:blur.contentView.bottomAnchor],
            [tint.leadingAnchor constraintEqualToAnchor:blur.contentView.leadingAnchor],
            [tint.trailingAnchor constraintEqualToAnchor:blur.contentView.trailingAnchor],

            [label.leadingAnchor constraintEqualToAnchor:blur.contentView.leadingAnchor constant:14],
            [label.trailingAnchor constraintEqualToAnchor:blur.contentView.trailingAnchor constant:-14],
            [label.topAnchor constraintEqualToAnchor:blur.contentView.topAnchor constant:9],
            [label.bottomAnchor constraintEqualToAnchor:blur.contentView.bottomAnchor constant:-9],

            [pill.centerXAnchor constraintEqualToAnchor:window.centerXAnchor],
            [pill.bottomAnchor constraintEqualToAnchor:window.safeAreaLayoutGuide.bottomAnchor constant:-72],
            [pill.leadingAnchor constraintGreaterThanOrEqualToAnchor:window.leadingAnchor constant:40],
            [pill.trailingAnchor constraintLessThanOrEqualToAnchor:window.trailingAnchor constant:-40],
        ]];

        [UIView animateWithDuration:0.26
                              delay:0
                            options:UIViewAnimationOptionCurveEaseOut
                         animations:^{
            pill.alpha = 1.0;
            pill.transform = CGAffineTransformIdentity;
        } completion:^(BOOL finished) {
            [UIView animateWithDuration:0.28
                                  delay:1.7
                                options:UIViewAnimationOptionCurveEaseIn
                             animations:^{
                pill.alpha = 0.0;
                pill.transform = CGAffineTransformMakeScale(0.96, 0.96);
            } completion:^(BOOL done) {
                [pill removeFromSuperview];
            }];
        }];
    });
}

@end

#pragma mark - 插件卡片行


static UIImage *DPOClownIcon(CGFloat size, BOOL dark) {
    CGSize canvas = CGSizeMake(size, size);
    UIGraphicsImageRendererFormat *format = [UIGraphicsImageRendererFormat defaultFormat];
    format.opaque = NO;
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:canvas format:format];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        CGContextRef c = ctx.CGContext;
        CGFloat s = size;
        // 浅色：白脸黑线；深色：深灰脸浅色线，避免白底图标在深色卡片上过亮。
        [[UIColor colorWithWhite:dark ? 0.22 : 0.98 alpha:1.0] setFill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(s * 0.16, s * 0.20, s * 0.68, s * 0.68)] fill];
        [[UIColor colorWithWhite:dark ? 0.92 : 0.05 alpha:1.0] setStroke];
        UIBezierPath *outline = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(s * 0.16, s * 0.20, s * 0.68, s * 0.68)];
        outline.lineWidth = MAX(1.0, s * 0.055);
        [outline stroke];
        // 两侧头发
        [[UIColor colorWithWhite:dark ? 0.90 : 0.05 alpha:1.0] setFill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(s * 0.05, s * 0.34, s * 0.20, s * 0.26)] fill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(s * 0.75, s * 0.34, s * 0.20, s * 0.26)] fill];
        // 眼睛
        [[UIColor colorWithWhite:dark ? 0.92 : 0.05 alpha:1.0] setFill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(s * 0.33, s * 0.40, s * 0.10, s * 0.12)] fill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(s * 0.57, s * 0.40, s * 0.10, s * 0.12)] fill];
        // 灰色圆鼻子
        [[UIColor colorWithWhite:0.45 alpha:1.0] setFill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(s * 0.44, s * 0.53, s * 0.12, s * 0.12)] fill];
        // 微笑
        [[UIColor colorWithWhite:dark ? 0.92 : 0.05 alpha:1.0] setStroke];
        UIBezierPath *smile = [UIBezierPath bezierPathWithArcCenter:CGPointMake(s * 0.50, s * 0.62)
                                                            radius:s * 0.22
                                                        startAngle:0.20 * M_PI
                                                          endAngle:0.80 * M_PI
                                                         clockwise:YES];
        smile.lineWidth = MAX(1.0, s * 0.045);
        [smile stroke];
        (void)c;
    }];
}

@interface DPOPluginGroupCell ()
@property (nonatomic, strong) UIView *iconBackground;
@property (nonatomic, strong) UIImageView *iconView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *versionLabel;
@property (nonatomic, strong) UILabel *subtitleLabel;
@property (nonatomic, strong) UIImageView *chevronView;
@property (nonatomic, strong) UIStackView *textStack;
@property (nonatomic, strong) UIStackView *rowStack;
@property (nonatomic, strong) UIView *separator;
@property (nonatomic, assign) BOOL openable;
@end

@implementation DPOPluginGroupCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = DPOColorCard();
        self.contentView.backgroundColor = DPOColorCard();
        // 点击插件行进入插件时，不显示选中高亮
        self.selectionStyle = UITableViewCellSelectionStyleNone;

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
        _titleLabel.font = DPOFont(13.5, UIFontWeightMedium);
        _titleLabel.textColor = UIColor.labelColor;
        _titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;

        _versionLabel = [[UILabel alloc] init];
        _versionLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _versionLabel.font = DPOFontMonospaced(11.0, UIFontWeightMedium);
        _versionLabel.textColor = DPOColorTertiary();
        _versionLabel.textAlignment = NSTextAlignmentRight;
        [_versionLabel setContentCompressionResistancePriority:UILayoutPriorityRequired
                                                      forAxis:UILayoutConstraintAxisHorizontal];

        _subtitleLabel = [[UILabel alloc] init];
        _subtitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _subtitleLabel.font = DPOFont(12.0, UIFontWeightRegular);
        _subtitleLabel.textColor = DPOColorSecondary();
        _subtitleLabel.lineBreakMode = NSLineBreakByTruncatingTail;

        _chevronView = [[UIImageView alloc] initWithImage:
            [UIImage systemImageNamed:@"chevron.right"
                    withConfiguration:[UIImageSymbolConfiguration
                                         configurationWithPointSize:12.0
                                         weight:UIImageSymbolWeightMedium]]];
        _chevronView.translatesAutoresizingMaskIntoConstraints = NO;
        _chevronView.tintColor = DPOColorTertiary();
        _chevronView.contentMode = UIViewContentModeScaleAspectFit;
        [self.contentView addSubview:_chevronView];

        _textStack = [[UIStackView alloc] initWithArrangedSubviews:@[ _titleLabel, _subtitleLabel ]];
        _textStack.translatesAutoresizingMaskIntoConstraints = NO;
        _textStack.axis = UILayoutConstraintAxisVertical;
        _textStack.alignment = UIStackViewAlignmentLeading;
        _textStack.spacing = 2.0;

        _rowStack = [[UIStackView alloc] initWithArrangedSubviews:@[ _iconBackground, _titleLabel ]];
        _rowStack.translatesAutoresizingMaskIntoConstraints = NO;
        _rowStack.axis = UILayoutConstraintAxisHorizontal;
        _rowStack.alignment = UIStackViewAlignmentCenter;
        _rowStack.spacing = 13.0;
        [self.contentView addSubview:_rowStack];
        [self.contentView addSubview:_versionLabel];

        _separator = [[UIView alloc] init];
        _separator.translatesAutoresizingMaskIntoConstraints = NO;
        _separator.backgroundColor = [DPOColorSeparator() colorWithAlphaComponent:0.12];
        [self.contentView addSubview:_separator];

        [NSLayoutConstraint activateConstraints:@[
            [_iconBackground.widthAnchor constraintEqualToConstant:34],
            [_iconBackground.heightAnchor constraintEqualToConstant:34],

            [_iconView.centerXAnchor constraintEqualToAnchor:_iconBackground.centerXAnchor],
            [_iconView.centerYAnchor constraintEqualToAnchor:_iconBackground.centerYAnchor],
            [_iconView.widthAnchor constraintEqualToConstant:18],
            [_iconView.heightAnchor constraintEqualToConstant:18],

            [_rowStack.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
            [_rowStack.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
            [_rowStack.trailingAnchor constraintLessThanOrEqualToAnchor:_versionLabel.leadingAnchor constant:-10],

            [_versionLabel.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-18],
            [_versionLabel.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],

            [_chevronView.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
            [_chevronView.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
            [_chevronView.widthAnchor constraintEqualToConstant:8],
            [_chevronView.heightAnchor constraintEqualToConstant:14],

            [_separator.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:63],
            [_separator.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor],
            [_separator.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor],
            [_separator.heightAnchor constraintEqualToConstant:0.5],
        ]];
    }
    return self;
}

- (void)configureWithGroup:(DPOPluginGroup *)group expanded:(BOOL)expanded {
    NSString *name = group.name.length > 0 ? group.name : @"未命名插件";
    self.titleLabel.text = name;

    NSString *cleanVersion = DPODisplayVersion(group.version);
    NSString *versionText = cleanVersion.length > 0
                                ? [NSString stringWithFormat:@"v%@", cleanVersion]
                                : @"";
    self.versionLabel.text = versionText;
    self.versionLabel.hidden = (versionText.length == 0);

    NSMutableArray<NSString *> *titles = [NSMutableArray array];
    for (DPOFeature *feature in group.features) {
        NSString *title = [feature.title stringByTrimmingCharactersInSet:
                               [NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (title.length == 0) continue;
        if ([title caseInsensitiveCompare:name] == NSOrderedSame) continue;
        if ([titles containsObject:title]) continue;
        [titles addObject:title];
        if (titles.count >= 2) break;
    }
    self.subtitleLabel.text = [titles componentsJoinedByString:@" · "];
    self.subtitleLabel.hidden = YES;

    NSUInteger seed = labs((long)[group.imagePath hash]) + group.name.length;
    NSArray<UIColor *> *colors = DPOAvatarColors(seed);

    (void)colors;
    self.iconBackground.layer.borderWidth = 0.6;
    [self dpo_updateIconAppearance];

    BOOL openable = NO;
    for (DPOFeature *feature in group.features) {
        if (!feature.isSwitch && feature.item != nil) {
            openable = YES;
            break;
        }
    }
    self.openable = openable;
    self.chevronView.hidden = YES;
    self.chevronView.transform = expanded ? CGAffineTransformMakeRotation(M_PI_2)
                                          : CGAffineTransformIdentity;
}

- (void)dpo_updateIconAppearance {
    BOOL dark = DPOSystemIsDarkMode();
    self.iconBackground.backgroundColor = dark
        ? [UIColor colorWithWhite:0.14 alpha:1.0]
        : [UIColor colorWithWhite:0.96 alpha:1.0];
    self.iconBackground.layer.borderColor =
        [[DPOColorSeparator() colorWithAlphaComponent:0.5]
            resolvedColorWithTraitCollection:self.traitCollection].CGColor;
    self.iconView.image = DPOClownIcon(24.0, dark);
    self.iconView.tintColor = nil;
}

- (void)traitCollectionDidChange:(UITraitCollection *)previousTraitCollection {
    [super traitCollectionDidChange:previousTraitCollection];
    if (@available(iOS 13.0, *)) {
        if (![self.traitCollection hasDifferentColorAppearanceComparedToTraitCollection:previousTraitCollection]) return;
    }
    [self dpo_updateIconAppearance];
}

- (void)prepareForReuse {
    [super prepareForReuse];
    self.subtitleLabel.hidden = NO;
    self.versionLabel.hidden = NO;
}

@end

#pragma mark - DPOGlassPopup

static __weak UIView *DPOCurrentGlassPopup = nil;

@implementation DPOGlassPopup

+ (void)showTitle:(NSString *)title message:(NSString *)message {
    if (title.length == 0) return;

    DPORunOnMain(^{
        UIWindow *window = DPOKeyWindow();
        if (window == nil) return;

        [DPOCurrentGlassPopup removeFromSuperview];

        BOOL dark = DPOSystemIsDarkMode();
        UIView *overlay = [[UIView alloc] initWithFrame:window.bounds];
        if (@available(iOS 13.0, *)) { overlay.overrideUserInterfaceStyle = DPOSystemInterfaceStyle(); }
        overlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        overlay.backgroundColor = [UIColor colorWithWhite:0.0 alpha:dark ? 0.32 : 0.05];
        overlay.alpha = 0.0;
        [window addSubview:overlay];
        DPOCurrentGlassPopup = overlay;

        // 点空白处关闭
        UIControl *backdrop = [[UIControl alloc] initWithFrame:overlay.bounds];
        backdrop.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        backdrop.backgroundColor = UIColor.clearColor;
        [backdrop addTarget:self action:@selector(dpo_dismiss) forControlEvents:UIControlEventTouchUpInside];
        [overlay addSubview:backdrop];

        // 阴影放在外层容器上，玻璃本体自己负责圆角裁剪
        UIView *card = [[UIView alloc] init];
        card.translatesAutoresizingMaskIntoConstraints = NO;
        card.backgroundColor = UIColor.clearColor;
        card.layer.shadowColor = UIColor.blackColor.CGColor;
        card.layer.shadowOpacity = dark ? 0.36 : 0.16;
        card.layer.shadowRadius = 30.0;
        card.layer.shadowOffset = CGSizeMake(0, 14);
        card.alpha = 0.0;
        card.transform = CGAffineTransformMakeScale(0.9, 0.9);
        [overlay addSubview:card];

        UIVisualEffectView *glass = [[UIVisualEffectView alloc] initWithEffect:
            [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial]];
        glass.translatesAutoresizingMaskIntoConstraints = NO;
        glass.layer.cornerRadius = 26.0;
        glass.layer.cornerCurve = kCACornerCurveContinuous;
        glass.clipsToBounds = YES;
        glass.layer.borderWidth = 1.0 / UIScreen.mainScreen.scale;
        glass.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:dark ? 0.24 : 0.62].CGColor;
        [card addSubview:glass];

        // 清透感：极淡白 tint
        UIView *tint = [[UIView alloc] init];
        tint.translatesAutoresizingMaskIntoConstraints = NO;
        tint.backgroundColor = [UIColor colorWithWhite:1.0 alpha:dark ? 0.06 : 0.10];
        tint.userInteractionEnabled = NO;
        [glass.contentView addSubview:tint];

        UILabel *titleLabel = [[UILabel alloc] init];
        titleLabel.text = title;
        titleLabel.font = [UIFont systemFontOfSize:22.0 weight:UIFontWeightBold];
        titleLabel.textColor = UIColor.labelColor;
        titleLabel.textAlignment = NSTextAlignmentCenter;
        titleLabel.numberOfLines = 1;

        UILabel *messageLabel = [[UILabel alloc] init];
        messageLabel.text = message;
        messageLabel.font = DPOFont(12.5, UIFontWeightRegular);
        messageLabel.textColor = DPOColorSecondary();
        messageLabel.textAlignment = NSTextAlignmentCenter;
        messageLabel.numberOfLines = 0;

        UIButton *actionButton = [UIButton buttonWithType:UIButtonTypeSystem];
        [actionButton setTitle:@"知道啦" forState:UIControlStateNormal];
        actionButton.titleLabel.font = DPOFont(13.0, UIFontWeightMedium);
        [actionButton setTitleColor:DPOColorAccent() forState:UIControlStateNormal];
        actionButton.backgroundColor = [UIColor colorWithWhite:1.0 alpha:dark ? 0.14 : 0.55];
        actionButton.layer.cornerRadius = 12.0;
        actionButton.layer.cornerCurve = kCACornerCurveContinuous;
        actionButton.layer.borderWidth = 1.0 / UIScreen.mainScreen.scale;
        actionButton.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:dark ? 0.22 : 0.75].CGColor;
        [actionButton addTarget:self action:@selector(dpo_dismiss) forControlEvents:UIControlEventTouchUpInside];

        UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[ titleLabel, messageLabel, actionButton ]];
        stack.translatesAutoresizingMaskIntoConstraints = NO;
        stack.axis = UILayoutConstraintAxisVertical;
        stack.alignment = UIStackViewAlignmentFill;
        stack.spacing = 10.0;
        [stack setCustomSpacing:14.0 afterView:messageLabel];
        [glass.contentView addSubview:stack];

        NSLayoutConstraint *cardWidth = [card.widthAnchor constraintEqualToConstant:272.0];

        [NSLayoutConstraint activateConstraints:@[
            [glass.topAnchor constraintEqualToAnchor:card.topAnchor],
            [glass.leadingAnchor constraintEqualToAnchor:card.leadingAnchor],
            [glass.trailingAnchor constraintEqualToAnchor:card.trailingAnchor],
            [glass.bottomAnchor constraintEqualToAnchor:card.bottomAnchor],

            [tint.topAnchor constraintEqualToAnchor:glass.contentView.topAnchor],
            [tint.leadingAnchor constraintEqualToAnchor:glass.contentView.leadingAnchor],
            [tint.trailingAnchor constraintEqualToAnchor:glass.contentView.trailingAnchor],
            [tint.bottomAnchor constraintEqualToAnchor:glass.contentView.bottomAnchor],

            [stack.topAnchor constraintEqualToAnchor:glass.contentView.topAnchor constant:24.0],
            [stack.leadingAnchor constraintEqualToAnchor:glass.contentView.leadingAnchor constant:22.0],
            [stack.trailingAnchor constraintEqualToAnchor:glass.contentView.trailingAnchor constant:-22.0],
            [stack.bottomAnchor constraintEqualToAnchor:glass.contentView.bottomAnchor constant:-20.0],

            [actionButton.heightAnchor constraintEqualToConstant:38.0],

            cardWidth,
            [card.centerXAnchor constraintEqualToAnchor:overlay.centerXAnchor],
            [card.centerYAnchor constraintEqualToAnchor:overlay.centerYAnchor constant:-6.0],
        ]];

        [window layoutIfNeeded];
        card.layer.shadowPath =
            [UIBezierPath bezierPathWithRoundedRect:card.bounds cornerRadius:26.0].CGPath;

        [UIView animateWithDuration:0.22 animations:^{
            overlay.alpha = 1.0;
        }];

        [UIView animateWithDuration:0.44
                              delay:0.0
             usingSpringWithDamping:0.78
              initialSpringVelocity:0.4
                            options:UIViewAnimationOptionCurveEaseOut
                         animations:^{
            card.alpha = 1.0;
            card.transform = CGAffineTransformIdentity;
        } completion:nil];
    });
}

+ (void)dpo_dismiss {
    UIView *overlay = DPOCurrentGlassPopup;
    if (overlay == nil) return;
    DPOCurrentGlassPopup = nil;

    for (UIView *subview in overlay.subviews) {
        if (subview.layer.shadowOpacity > 0.0) {
            [UIView animateWithDuration:0.16 animations:^{
                subview.alpha = 0.0;
                subview.transform = CGAffineTransformMakeScale(0.94, 0.94);
            }];
        }
    }
    [UIView animateWithDuration:0.2
                          delay:0.04
                        options:UIViewAnimationOptionCurveEaseIn
                     animations:^{
        overlay.alpha = 0.0;
    } completion:^(BOOL finished) {
        [overlay removeFromSuperview];
    }];
}

@end

#pragma mark - 搜索结果行

@interface DPOResultCell ()
@property (nonatomic, strong) UIView *iconTile;
@property (nonatomic, strong) UILabel *iconLabel;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *locationLabel;
@property (nonatomic, strong) UIImageView *chevronView;
@property (nonatomic, strong) UIView *separator;
@end

@implementation DPOResultCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = DPOColorCard();
        self.contentView.backgroundColor = DPOColorCard();
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self dpo_setup];
    }
    return self;
}

- (void)dpo_setup {
    _iconTile = [[UIView alloc] init];
    _iconTile.translatesAutoresizingMaskIntoConstraints = NO;
    _iconTile.layer.cornerRadius = 9.0;
    _iconTile.layer.cornerCurve = kCACornerCurveContinuous;
    [self.contentView addSubview:_iconTile];

    _iconLabel = [[UILabel alloc] init];
    _iconLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _iconLabel.font = DPOFont(15.0, UIFontWeightSemibold);
    _iconLabel.textAlignment = NSTextAlignmentCenter;
    [_iconTile addSubview:_iconLabel];

    _titleLabel = [[UILabel alloc] init];
    _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _titleLabel.font = DPOFont(16.0, UIFontWeightRegular);
    _titleLabel.textColor = UIColor.labelColor;
    _titleLabel.numberOfLines = 1;
    [self.contentView addSubview:_titleLabel];

    _locationLabel = [[UILabel alloc] init];
    _locationLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _locationLabel.font = DPOFont(12.0, UIFontWeightRegular);
    _locationLabel.textColor = DPOColorTertiary();
    _locationLabel.textAlignment = NSTextAlignmentRight;
    _locationLabel.numberOfLines = 1;
    _locationLabel.lineBreakMode = NSLineBreakByTruncatingHead;
    [_locationLabel setContentCompressionResistancePriority:749 forAxis:UILayoutConstraintAxisHorizontal];
    [self.contentView addSubview:_locationLabel];

    _chevronView = [[UIImageView alloc] initWithImage:
                        [UIImage systemImageNamed:@"chevron.right"
                                withConfiguration:[UIImageSymbolConfiguration
                                                     configurationWithPointSize:12.0
                                                     weight:UIImageSymbolWeightMedium]]];
    _chevronView.translatesAutoresizingMaskIntoConstraints = NO;
    _chevronView.tintColor = DPOColorTertiary();
    _chevronView.contentMode = UIViewContentModeScaleAspectFit;
    [self.contentView addSubview:_chevronView];

    _separator = [[UIView alloc] init];
    _separator.translatesAutoresizingMaskIntoConstraints = NO;
    _separator.backgroundColor = [DPOColorSeparator() colorWithAlphaComponent:0.12];
    [self.contentView addSubview:_separator];

    [NSLayoutConstraint activateConstraints:@[
        [_iconTile.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
        [_iconTile.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
        [_iconTile.widthAnchor constraintEqualToConstant:32],
        [_iconTile.heightAnchor constraintEqualToConstant:32],

        [_iconLabel.centerXAnchor constraintEqualToAnchor:_iconTile.centerXAnchor],
        [_iconLabel.centerYAnchor constraintEqualToAnchor:_iconTile.centerYAnchor],

        [_titleLabel.leadingAnchor constraintEqualToAnchor:_iconTile.trailingAnchor constant:13],
        [_titleLabel.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
        [_titleLabel.topAnchor constraintGreaterThanOrEqualToAnchor:self.contentView.topAnchor constant:13],
        [_titleLabel.bottomAnchor constraintLessThanOrEqualToAnchor:self.contentView.bottomAnchor constant:-13],

        [_chevronView.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
        [_chevronView.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
        [_chevronView.widthAnchor constraintEqualToConstant:8],
        [_chevronView.heightAnchor constraintEqualToConstant:14],

        [_locationLabel.trailingAnchor constraintEqualToAnchor:_chevronView.leadingAnchor constant:-8],
        [_locationLabel.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
        [_locationLabel.leadingAnchor constraintGreaterThanOrEqualToAnchor:_titleLabel.trailingAnchor constant:10],

        [_separator.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:61],
        [_separator.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor],
        [_separator.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor],
        [_separator.heightAnchor constraintEqualToConstant:0.5],
    ]];

    NSLayoutConstraint *locationMax = [_locationLabel.widthAnchor
        constraintLessThanOrEqualToAnchor:self.contentView.widthAnchor multiplier:0.46];
    locationMax.priority = 750;
    locationMax.active = YES;

    NSLayoutConstraint *titleMax = [_titleLabel.widthAnchor
        constraintLessThanOrEqualToAnchor:self.contentView.widthAnchor multiplier:0.62];
    titleMax.priority = 751;
    titleMax.active = YES;
}

- (void)prepareForReuse {
    [super prepareForReuse];
    self.titleLabel.attributedText = nil;
    self.locationLabel.text = nil;
}

- (void)configureTitle:(NSString *)title
              location:(NSString *)location
            pluginName:(NSString *)pluginName
                 query:(NSString *)query
            firstInSet:(BOOL)firstInSet
             lastInSet:(BOOL)lastInSet {

    NSMutableAttributedString *text = [[NSMutableAttributedString alloc] initWithString:title ?: @""];
    [text addAttributes:@{ NSFontAttributeName: DPOFont(16.0, UIFontWeightRegular),
                           NSForegroundColorAttributeName: UIColor.labelColor }
                  range:NSMakeRange(0, text.length)];

    NSRange match = DPOMatchRangeInString(title, query);
    if (match.location != NSNotFound) {
        [text addAttributes:@{ NSFontAttributeName: DPOFont(16.0, UIFontWeightSemibold),
                               NSForegroundColorAttributeName: DPOColorAccent() }
                      range:match];
    }
    self.titleLabel.attributedText = text;
    self.locationLabel.text = location;

    NSString *name = pluginName.length > 0 ? pluginName : @"·";
    NSInteger seed = 0;
    for (NSUInteger index = 0; index < name.length; index++) {
        seed += (NSInteger)[name characterAtIndex:index];
    }
    NSArray<UIColor *> *palette = DPOAvatarColors(seed);
    UIColor *tint = palette.firstObject ?: DPOColorAccent();
    self.iconTile.backgroundColor = [tint colorWithAlphaComponent:0.15];
    self.iconLabel.textColor = tint;
    NSRange firstRange = [name rangeOfComposedCharacterSequenceAtIndex:0];
    self.iconLabel.text = [name substringWithRange:firstRange];
}

@end
