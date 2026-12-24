
#import "DPOPluginDetailViewController.h"
#import "DPOHarvester.h"
#import "DPOViews.h"
#import "DPOTheme.h"
#import "DPORuntime.h"

@interface DPOPluginDetailViewController () <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) DPOPluginGroup *group;
@property (nonatomic, strong) UITableView *tableView;
@end

@implementation DPOPluginDetailViewController

- (instancetype)initWithGroup:(DPOPluginGroup *)group {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _group = group;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    if (@available(iOS 13.0, *)) {
        UIUserInterfaceStyle style = DPOSystemInterfaceStyle();
        if (style != UIUserInterfaceStyleUnspecified) {
            self.overrideUserInterfaceStyle = style;
        }
    }

    self.title = self.group.name;
    self.view.backgroundColor = DPOPageBackgroundColor();

    _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleInsetGrouped];
    _tableView.translatesAutoresizingMaskIntoConstraints = NO;
    _tableView.dataSource = self;
    _tableView.delegate = self;
    _tableView.backgroundColor = UIColor.clearColor;
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    _tableView.estimatedRowHeight = 64;
    if (@available(iOS 15.0, *)) {
        _tableView.sectionHeaderTopPadding = 0;
    }
    [_tableView registerClass:[DPOFeatureCell class] forCellReuseIdentifier:@"feature"];
    [self.view addSubview:_tableView];

    [NSLayoutConstraint activateConstraints:@[
        [_tableView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [_tableView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [_tableView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_tableView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
    ]];

}

- (UIView *)dpo_makeHeroHeader {
    CGFloat width = self.view.bounds.size.width;
    UIView *container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 112)];

    DPOGlassCardView *card = [[DPOGlassCardView alloc] initWithCornerRadius:16.0];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [container addSubview:card];

    DPOPluginHeaderView *header = [[DPOPluginHeaderView alloc] initWithFrame:CGRectZero];
    header.translatesAutoresizingMaskIntoConstraints = NO;
    [header configureWithGroup:self.group];
    [card.contentView addSubview:header];

    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:container.topAnchor constant:8],
        [card.leadingAnchor constraintEqualToAnchor:container.leadingAnchor constant:16],
        [card.trailingAnchor constraintEqualToAnchor:container.trailingAnchor constant:-16],
        [card.heightAnchor constraintEqualToConstant:92],

        [header.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [header.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [header.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [header.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor],
    ]];
    return container;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (@available(iOS 13.0, *)) {
        UIUserInterfaceStyle style = DPOSystemInterfaceStyle();
        if (style != UIUserInterfaceStyleUnspecified) {
            self.overrideUserInterfaceStyle = style;
        }
    }
    self.navigationController.navigationBarHidden = NO;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    UIView *header = self.tableView.tableHeaderView;
    if (header != nil && fabs(header.frame.size.width - self.tableView.bounds.size.width) > 0.5) {
        CGRect frame = header.frame;
        frame.size.width = self.tableView.bounds.size.width;
        header.frame = frame;
        self.tableView.tableHeaderView = header;
    }
}

#pragma mark - 数据

- (NSArray<DPOFeature *> *)features {
    return self.group.features ?: @[];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.features.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return nil;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    DPOFeatureCell *cell = [tableView dequeueReusableCellWithIdentifier:@"feature" forIndexPath:indexPath];
    if (indexPath.row < 0 || (NSUInteger)indexPath.row >= self.features.count) return cell;

    DPOFeature *feature = self.features[(NSUInteger)indexPath.row];
    __weak typeof(self) weakSelf = self;
    [cell configureWithFeature:feature showsPluginName:NO query:nil];
    cell.onSwitchChange = ^(BOOL isOn) {
        __strong typeof(weakSelf) self = weakSelf;
        [DPOHarvester setFeature:feature enabled:isOn];
        [self.tableView reloadRowsAtIndexPaths:@[ indexPath ]
                              withRowAnimation:UITableViewRowAnimationNone];
    };
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.row < 0 || (NSUInteger)indexPath.row >= self.features.count) return;

    DPOFeature *feature = self.features[(NSUInteger)indexPath.row];
    DPOHapticImpact(UIImpactFeedbackStyleLight);
    [DPOHarvester activateFeature:feature from:self];
}

@end
