

#import "DPOModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface DPOPackageResolver : NSObject

+ (instancetype)shared;

- (DPOPluginInfo *)infoForImagePath:(NSString *)path;

- (void)prewarm;

- (NSString *)versionForPluginName:(NSString *)name;

@end

NS_ASSUME_NONNULL_END
