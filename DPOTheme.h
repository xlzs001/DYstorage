

#import "DPOCommon.h"

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT UIColor *DPOColorAccent(void);
FOUNDATION_EXPORT UIColor *DPOColorAccentSoft(void);
FOUNDATION_EXPORT UIColor *DPOColorBackground(void);
FOUNDATION_EXPORT UIColor *DPOColorCard(void);
FOUNDATION_EXPORT UIColor *DPOColorSeparator(void);
FOUNDATION_EXPORT UIColor *DPOColorSecondary(void);
FOUNDATION_EXPORT UIColor *DPOColorTertiary(void);
FOUNDATION_EXPORT UIColor *DPOColorFill(void);

FOUNDATION_EXPORT NSArray<UIColor *> *DPOAvatarColors(NSInteger seed);

/// 读取系统级浅色/深色（不依赖 App 自身可能写死的界面样式）
FOUNDATION_EXPORT UIUserInterfaceStyle DPOSystemInterfaceStyle(void);
FOUNDATION_EXPORT BOOL DPOSystemIsDarkMode(void);

FOUNDATION_EXPORT UIFont *DPOFont(CGFloat size, UIFontWeight weight);
FOUNDATION_EXPORT UIFont *DPOFontMonospaced(CGFloat size, UIFontWeight weight);

#pragma mark - 液态玻璃令牌

/// 页面底色（带一点紫调的浅色，给玻璃提供可折射的底层）
FOUNDATION_EXPORT UIColor *DPOPageBackgroundColor(void);
/// 背景光斑颜色（粉 / 蓝 / 紫三团，给玻璃提供色彩变化）
FOUNDATION_EXPORT NSArray<UIColor *> *DPOBackgroundOrbColors(void);

/// 玻璃的「体」：常态 / 抬升态（按下）
FOUNDATION_EXPORT UIColor *DPOGlassFillColor(void);
FOUNDATION_EXPORT UIColor *DPOGlassFillColorElevated(void);
/// 玻璃边缘描边与顶部高光
FOUNDATION_EXPORT UIColor *DPOGlassBorderColor(void);
FOUNDATION_EXPORT UIColor *DPOGlassSpecularColor(void);
/// 玻璃投影色
FOUNDATION_EXPORT UIColor *DPOGlassShadowColor(void);

FOUNDATION_EXPORT CGFloat DPOGlassCornerRadius(void);
FOUNDATION_EXPORT CGFloat DPOGlassCapsuleRadius(void);

/// 回退用的模糊材质（iOS 26 以下的系统材质）
FOUNDATION_EXPORT UIBlurEffect *DPOGlassBlurEffect(void);
/// 给 UIVisualEffectView 上玻璃效果：iOS 26+ 用运行时探测到的 UIGlassEffect，
/// 探测失败或异常时静默回退到 DPOGlassBlurEffect()。
FOUNDATION_EXPORT void DPOApplyGlassEffect(UIVisualEffectView *blurView);

NS_ASSUME_NONNULL_END
