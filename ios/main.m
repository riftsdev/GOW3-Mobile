#import <UIKit/UIKit.h>
#import <Metal/Metal.h>
#import <mach/mach.h>

@interface ProbeController : UIViewController
@end
@implementation ProbeController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.07 green:0.08 blue:0.11 alpha:1];
    UIStackView *stack = [[UIStackView alloc] init];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 16;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];
    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [stack.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:24],
        [stack.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-24],
        [stack.centerYAnchor constraintEqualToAnchor:safe.centerYAnchor]
    ]];
    UILabel *title = [[UILabel alloc] init];
    title.text = @"GOW3 MOBILE • Alpha 0.1";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont boldSystemFontOfSize:25];
    title.numberOfLines = 0;
    [stack addArrangedSubview:title];
    UILabel *status = [[UILabel alloc] init];
    status.textColor = UIColor.whiteColor;
    status.font = [UIFont monospacedSystemFontOfSize:15 weight:UIFontWeightRegular];
    status.numberOfLines = 0;
    [stack addArrangedSubview:status];
    UILabel *note = [[UILabel alloc] init];
    note.text = @"Diagnóstico de compatibilidade. Ainda não executa o jogo.";
    note.textColor = UIColor.lightGrayColor;
    note.numberOfLines = 0;
    [stack addArrangedSubview:note];
    id<MTLDevice> gpu = MTLCreateSystemDefaultDevice();
    unsigned long long ram = NSProcessInfo.processInfo.physicalMemory / (1024ull * 1024ull);
    NSString *base = [NSString stringWithFormat:@"iOS: %@\nMemória física: %llu MiB\nGPU: %@\n", UIDevice.currentDevice.systemVersion, ram, gpu.name ?: @"Indisponível"];
    id<MTLCommandQueue> queue = [gpu newCommandQueue];
    id<MTLBuffer> buffer = [gpu newBufferWithLength:256 options:MTLResourceStorageModeShared];
    id<MTLCommandBuffer> cmd = [queue commandBuffer];
    id<MTLBlitCommandEncoder> blit = [cmd blitCommandEncoder];
    if (!gpu || !queue || !buffer || !cmd || !blit) {
        status.text = [base stringByAppendingString:@"Teste Metal: FALHOU"];
        return;
    }
    [blit fillBuffer:buffer range:NSMakeRange(0,256) value:0xA5];
    [blit endEncoding];
    status.text = [base stringByAppendingString:@"Teste Metal: executando..."];
    [cmd addCompletedHandler:^(id<MTLCommandBuffer> done) {
        BOOL ok = done.status == MTLCommandBufferStatusCompleted;
        const uint8_t *p = buffer.contents;
        for (NSUInteger i=0; ok && i<256; ++i) if (p[i] != 0xA5) ok=NO;
        NSString *result = ok ? @"Teste Metal: OK (256 bytes)" : @"Teste Metal: FALHOU";
        dispatch_async(dispatch_get_main_queue(), ^{ status.text = [base stringByAppendingString:result]; });
    }];
    [cmd commit];
}
@end

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property(nonatomic,strong) UIWindow *window;
@end
@implementation AppDelegate
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController = [[ProbeController alloc] init];
    [self.window makeKeyAndVisible];
    return YES;
}
@end
int main(int argc, char *argv[]) {
    @autoreleasepool { return UIApplicationMain(argc, argv, nil, NSStringFromClass(AppDelegate.class)); }
}
