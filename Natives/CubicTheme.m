#import "CubicTheme.h"

@implementation CubicTheme

+ (UIColor *)bgMain {
    return [UIColor colorWithRed:10/255.0 green:10/255.0 blue:10/255.0 alpha:1.0];
}

+ (UIColor *)bgSidebar {
    return [UIColor colorWithRed:17/255.0 green:17/255.0 blue:19/255.0 alpha:1.0];
}

+ (UIColor *)bgCard {
    return [UIColor colorWithRed:17/255.0 green:17/255.0 blue:19/255.0 alpha:1.0];
}

+ (UIColor *)bgItemActive {
    return [UIColor colorWithRed:24/255.0 green:24/255.0 blue:26/255.0 alpha:1.0];
}

+ (UIColor *)bgInput {
    return [UIColor colorWithRed:10/255.0 green:10/255.0 blue:10/255.0 alpha:1.0];
}

+ (UIColor *)borderColor {
    return [UIColor colorWithWhite:1.0 alpha:0.09];
}

+ (UIColor *)borderHover {
    return [UIColor colorWithWhite:1.0 alpha:0.16];
}

+ (UIColor *)textPrimary {
    return [UIColor colorWithRed:244/255.0 green:244/255.0 blue:245/255.0 alpha:1.0];
}

+ (UIColor *)textSecondary {
    return [UIColor colorWithRed:161/255.0 green:161/255.0 blue:170/255.0 alpha:1.0];
}

+ (UIColor *)textMuted {
    return [UIColor colorWithRed:113/255.0 green:113/255.0 blue:122/255.0 alpha:1.0];
}

+ (UIColor *)accent {
    return [UIColor whiteColor];
}

+ (UIColor *)accentText {
    return [UIColor colorWithRed:10/255.0 green:10/255.0 blue:10/255.0 alpha:1.0];
}

+ (UIColor *)statusSuccess {
    return [UIColor colorWithRed:34/255.0 green:197/255.0 blue:94/255.0 alpha:1.0];
}

+ (UIColor *)statusWarning {
    return [UIColor colorWithRed:234/255.0 green:179/255.0 blue:8/255.0 alpha:1.0];
}

+ (UIColor *)statusError {
    return [UIColor colorWithRed:239/255.0 green:68/255.0 blue:68/255.0 alpha:1.0];
}

+ (UIColor *)statusInfo {
    return [UIColor colorWithRed:96/255.0 green:165/255.0 blue:250/255.0 alpha:1.0];
}

+ (void)applyGlobalAppearance {
    UINavigationBarAppearance *navAppearance = [[UINavigationBarAppearance alloc] init];
    [navAppearance configureWithOpaqueBackground];
    navAppearance.backgroundColor = [self bgSidebar];
    navAppearance.shadowColor = [self borderColor];
    navAppearance.titleTextAttributes = @{
        NSForegroundColorAttributeName: [self textPrimary],
        NSFontAttributeName: [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold]
    };
    navAppearance.largeTitleTextAttributes = @{
        NSForegroundColorAttributeName: [self textPrimary]
    };

    UINavigationBar *navBar = [UINavigationBar appearance];
    navBar.standardAppearance = navAppearance;
    navBar.scrollEdgeAppearance = navAppearance;
    navBar.compactAppearance = navAppearance;
    navBar.tintColor = [self textPrimary];

    UIToolbarAppearance *toolbarAppearance = [[UIToolbarAppearance alloc] init];
    [toolbarAppearance configureWithOpaqueBackground];
    toolbarAppearance.backgroundColor = [self bgSidebar];
    toolbarAppearance.shadowColor = [self borderColor];

    UIToolbar *toolbar = [UIToolbar appearance];
    toolbar.standardAppearance = toolbarAppearance;
    if (@available(iOS 15.0, *)) {
        toolbar.scrollEdgeAppearance = toolbarAppearance;
        toolbar.compactAppearance = toolbarAppearance;
    }
    toolbar.tintColor = [self textPrimary];

    [UISwitch appearance].onTintColor = [self statusSuccess];
    [UIProgressView appearance].progressTintColor = [self statusSuccess];
    [UIProgressView appearance].trackTintColor = [self bgItemActive];
    [UISlider appearance].minimumTrackTintColor = [self accent];
    [UISlider appearance].maximumTrackTintColor = [self bgItemActive];
}

+ (void)applyWindowTheme:(UIWindow *)window {
    window.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    window.backgroundColor = [self bgMain];
    window.tintColor = [self textPrimary];
}

+ (UIView *)buildBrandTitleView {
    UIStackView *stack = [[UIStackView alloc] initWithFrame:CGRectMake(0, 0, 178, 30)];
    stack.axis = UILayoutConstraintAxisHorizontal;
    stack.alignment = UIStackViewAlignmentCenter;
    stack.spacing = 7;

    UIView *iconBadge = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 24, 24)];
    iconBadge.translatesAutoresizingMaskIntoConstraints = NO;
    iconBadge.backgroundColor = [self accent];
    iconBadge.layer.cornerRadius = 5;
    [NSLayoutConstraint activateConstraints:@[
        [iconBadge.widthAnchor constraintEqualToConstant:24],
        [iconBadge.heightAnchor constraintEqualToConstant:24]
    ]];

    UIImageSymbolConfiguration *symCfg = [UIImageSymbolConfiguration configurationWithPointSize:13 weight:UIImageSymbolWeightBold];
    UIImageView *cubeIcon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"cube.fill" withConfiguration:symCfg]];
    cubeIcon.tintColor = [self accentText];
    cubeIcon.translatesAutoresizingMaskIntoConstraints = NO;
    [iconBadge addSubview:cubeIcon];
    [NSLayoutConstraint activateConstraints:@[
        [cubeIcon.centerXAnchor constraintEqualToAnchor:iconBadge.centerXAnchor],
        [cubeIcon.centerYAnchor constraintEqualToAnchor:iconBadge.centerYAnchor]
    ]];

    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = @"CubicLauncher";
    titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightBold];
    titleLabel.textColor = [self textPrimary];

    UILabel *pill = [[UILabel alloc] init];
    pill.text = @" iOS ";
    pill.font = [UIFont monospacedSystemFontOfSize:10 weight:UIFontWeightSemibold];
    pill.textColor = [self statusSuccess];
    pill.backgroundColor = [self bgItemActive];
    pill.layer.cornerRadius = 4;
    pill.layer.masksToBounds = YES;
    pill.layer.borderWidth = 1.0;
    pill.layer.borderColor = [self borderHover].CGColor;

    [stack addArrangedSubview:iconBadge];
    [stack addArrangedSubview:titleLabel];
    [stack addArrangedSubview:pill];

    return stack;
}

+ (void)stylePlayButton:(UIButton *)button {
    button.backgroundColor = [self accent];
    [button setTitleColor:[self accentText] forState:UIControlStateNormal];
    [button setTitleColor:[self textMuted] forState:UIControlStateDisabled];
    button.tintColor = [self accentText];
    button.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightBold];
    button.layer.cornerRadius = 6;
    button.layer.masksToBounds = YES;
}

+ (void)styleProfileField:(UITextField *)field {
    field.backgroundColor = [self bgInput];
    field.textColor = [self textPrimary];
    field.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    field.layer.cornerRadius = 6;
    field.layer.borderWidth = 1.0;
    field.layer.borderColor = [self borderHover].CGColor;
    field.layer.masksToBounds = YES;
}

+ (void)styleTableView:(UITableView *)tableView isSidebar:(BOOL)isSidebar {
    tableView.backgroundColor = isSidebar ? [self bgSidebar] : [self bgMain];
    tableView.separatorColor = [self borderColor];
}

+ (void)styleCardCell:(UITableViewCell *)cell {
    cell.backgroundColor = [self bgCard];
    cell.textLabel.textColor = [self textPrimary];
    cell.detailTextLabel.textColor = [self textSecondary];
    UIView *selectedBg = [[UIView alloc] init];
    selectedBg.backgroundColor = [self bgItemActive];
    selectedBg.layer.cornerRadius = 6;
    cell.selectedBackgroundView = selectedBg;
}

@end
