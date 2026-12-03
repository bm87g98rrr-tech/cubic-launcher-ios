#pragma once

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface CubicTheme : NSObject

// Exact CubicLauncher PC dark obsidian palette (from CubicLauncher/src/styles/shared/reset.css)
+ (UIColor *)bgMain;          // #0A0A0A
+ (UIColor *)bgSidebar;       // #111113
+ (UIColor *)bgCard;          // #111113
+ (UIColor *)bgItemActive;    // #18181A
+ (UIColor *)bgInput;         // #0A0A0A
+ (UIColor *)borderColor;     // rgba(255, 255, 255, 0.09)
+ (UIColor *)borderHover;     // rgba(255, 255, 255, 0.16)

+ (UIColor *)textPrimary;     // #F4F4F5
+ (UIColor *)textSecondary;   // #A1A1AA
+ (UIColor *)textMuted;       // #71717A

+ (UIColor *)accent;          // #FFFFFF
+ (UIColor *)accentText;      // #0A0A0A

+ (UIColor *)statusSuccess;   // #22C55E
+ (UIColor *)statusWarning;   // #EAB308
+ (UIColor *)statusError;     // #EF4444
+ (UIColor *)statusInfo;      // #60A5FA

+ (void)applyGlobalAppearance;
+ (void)applyWindowTheme:(UIWindow *)window;
+ (UIView *)buildBrandTitleView;
+ (void)stylePlayButton:(UIButton *)button;
+ (void)styleProfileField:(UITextField *)field;
+ (void)styleTableView:(UITableView *)tableView isSidebar:(BOOL)isSidebar;
+ (void)styleCardCell:(UITableViewCell *)cell;

@end

NS_ASSUME_NONNULL_END
