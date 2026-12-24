

#import "DPOTheme.h"

static UIColor *DPOColorFromRGB(NSUInteger rgb, CGFloat alpha) {
    return [UIColor colorWithRed:((rgb >> 16) & 0xFF) / 255.0
                           green:((rgb >> 8) & 0xFF) / 255.0
                            blue:(rgb & 0xFF) / 255.0
                           alpha:alpha];
}

UIColor *DPOColorAccent(void) {
    
    return DPOColorFromRGB(0xFE2C55, 1.0);
}

UIColor *DPOColorAccentSoft(void) {
    return [DPOColorAccent() colorWithAlphaComponent:0.12];
}

UIColor *DPOColorBackground(void) {
    return [UIColor systemGroupedBackgroundColor];
}

UIColor *DPOColorCard(void) {
    return [UIColor secondarySystemGroupedBackgroundColor];
}

UIColor *DPOColorSeparator(void) {
    return [UIColor separatorColor];
}

UIColor *DPOColorSecondary(void) {
    return [UIColor secondaryLabelColor];
}

UIColor *DPOColorTertiary(void) {
    return [UIColor tertiaryLabelColor];
}

UIColor *DPOColorFill(void) {
    return [UIColor tertiarySystemFillColor];
}

NSArray<UIColor *> *DPOAvatarColors(NSInteger seed) {
    static NSArray<NSArray<UIColor *> *> *palette = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        palette = @[
            @[ DPOColorFromRGB(0xFF6B81, 1), DPOColorFromRGB(0xFE2C55, 1) ],  
            @[ DPOColorFromRGB(0x6EA8FF, 1), DPOColorFromRGB(0x3D6BFF, 1) ],  
            @[ DPOColorFromRGB(0x7ED6A5, 1), DPOColorFromRGB(0x2BB673, 1) ],  
            @[ DPOColorFromRGB(0xFFC46B, 1), DPOColorFromRGB(0xFF8A3D, 1) ],  
            @[ DPOColorFromRGB(0xB39DFF, 1), DPOColorFromRGB(0x7B5CFF, 1) ],  
            @[ DPOColorFromRGB(0x6FD3E8, 1), DPOColorFromRGB(0x1FA8C9, 1) ],  
        ];
    });
    NSInteger index = labs(seed) % (NSInteger)palette.count;
    return palette[(NSUInteger)index];
}

UIUserInterfaceStyle DPOSystemInterfaceStyle(void) {
    if (@available(iOS 13.0, *)) {
        UIUserInterfaceStyle style = UIScreen.mainScreen.traitCollection.userInterfaceStyle;
        if (style == UIUserInterfaceStyleUnspecified) {
            style = UITraitCollection.currentTraitCollection.userInterfaceStyle;
        }
        if (style == UIUserInterfaceStyleUnspecified) {
            style = UIApplication.sharedApplication.windows.firstObject.traitCollection.userInterfaceStyle;
        }
        return style;
    }
    return UIUserInterfaceStyleUnspecified;
}

BOOL DPOSystemIsDarkMode(void) {
    if (@available(iOS 13.0, *)) {
        return DPOSystemInterfaceStyle() == UIUserInterfaceStyleDark;
    }
    return NO;
}

UIFont *DPOFont(CGFloat size, UIFontWeight weight) {
    UIFont *font = [UIFont systemFontOfSize:size weight:weight];
    if (font != nil) return font;
    return [UIFont systemFontOfSize:size];
}

UIFont *DPOFontMonospaced(CGFloat size, UIFontWeight weight) {
    UIFont *font = [UIFont monospacedDigitSystemFontOfSize:size weight:weight];
    return font ?: DPOFont(size, weight);
}

#pragma mark - 液态玻璃令牌

UIColor *DPOPageBackgroundColor(void) {
    return [UIColor systemGroupedBackgroundColor];
}

NSArray<UIColor *> *DPOBackgroundOrbColors(void) {
    return @[ UIColor.clearColor, UIColor.clearColor, UIColor.clearColor ];
}

UIColor *DPOGlassFillColor(void) {
    return DPOColorCard();
}

UIColor *DPOGlassFillColorElevated(void) {
    return [UIColor.labelColor colorWithAlphaComponent:0.06];
}

UIColor *DPOGlassBorderColor(void) {
    return [DPOColorSeparator() colorWithAlphaComponent:0.45];
}

UIColor *DPOGlassSpecularColor(void) {
    return UIColor.clearColor;
}

UIColor *DPOGlassShadowColor(void) {
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *trait) {
        return trait.userInterfaceStyle == UIUserInterfaceStyleDark
                   ? [UIColor colorWithWhite:0.0 alpha:0.32]
                   : [UIColor colorWithWhite:0.0 alpha:0.05];
    }];
}

CGFloat DPOGlassCornerRadius(void) {
    return 16.0;
}

CGFloat DPOGlassCapsuleRadius(void) {
    return 12.0;
}

UIBlurEffect *DPOGlassBlurEffect(void) {
    // SystemThinMaterial 会跟随系统深色/浅色模式自动切换，旧代码写死 Light
    // 导致深色模式下收纳页卡片仍然是刺眼的浅色毛玻璃。
    return [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterial];
}

void DPOApplyGlassEffect(UIVisualEffectView *blurView) {
    if (blurView == nil) return;

    static Class glassClass = Nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        glassClass = NSClassFromString(@"UIGlassEffect");
        if (glassClass == Nil) return;
        if (![glassClass respondsToSelector:NSSelectorFromString(@"effect")]) {
            glassClass = Nil;
            return;
        }
        if (![glassClass isSubclassOfClass:[UIBlurEffect class]]) {
            glassClass = Nil;
        }
    });

    if (glassClass != Nil) {
        @try {
            Method method = class_getClassMethod(glassClass, NSSelectorFromString(@"effect"));
            id effect = method != NULL
                            ? ((id (*)(id, SEL))method_getImplementation(method))((id)glassClass,
                                                                                  NSSelectorFromString(@"effect"))
                            : nil;
            if (effect != nil && [effect isKindOfClass:[UIBlurEffect class]]) {
                SEL setTint = NSSelectorFromString(@"setTintColor:");
                if ([effect respondsToSelector:setTint]) {
                    UIColor *glassTint = [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *trait) {
                        return trait.userInterfaceStyle == UIUserInterfaceStyleDark
                                   ? [UIColor.whiteColor colorWithAlphaComponent:0.06]
                                   : [UIColor.whiteColor colorWithAlphaComponent:0.10];
                    }];
                    ((void (*)(id, SEL, id))objc_msgSend)(effect, setTint, glassTint);
                }
                SEL setInteractive = NSSelectorFromString(@"setInteractive:");
                if ([effect respondsToSelector:setInteractive]) {
                    ((void (*)(id, SEL, BOOL))objc_msgSend)(effect, setInteractive, NO);
                }
                blurView.effect = effect;
                return;
            }
        } @catch (__unused NSException *exception) {
        }
    }

    blurView.effect = DPOGlassBlurEffect();
}
