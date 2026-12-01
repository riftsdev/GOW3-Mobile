#import <UIKit/UIKit.h>
#import <Metal/Metal.h>
#import <mach/mach.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import "sfo.h"

@interface ProbeController : UIViewController <UIDocumentPickerDelegate>
@property(nonatomic,strong) UILabel *gameStatus;
@end
@implementation ProbeController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.07 green:0.08 blue:0.11 alpha:1];
    UIStackView *stack = [[UIStackView alloc] init];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 12;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    UIScrollView *scroll = [[UIScrollView alloc] init];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:scroll];
    [scroll addSubview:stack];
    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [scroll.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor],
        [scroll.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor],
        [scroll.topAnchor constraintEqualToAnchor:safe.topAnchor],
        [scroll.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.leadingAnchor constant:24],
        [stack.trailingAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.trailingAnchor constant:-24],
        [stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:24],
        [stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-24],
        [stack.widthAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.widthAnchor constant:-48]
    ]];
    UILabel *title = [[UILabel alloc] init];
    title.text = @"GOW3 MOBILE • Alpha 0.2";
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
    UIButton *choose = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration *cfg = [UIButtonConfiguration filledButtonConfiguration];
    cfg.title = @"Selecionar pasta do jogo";
    cfg.baseBackgroundColor = [UIColor colorWithRed:0.55 green:0.16 blue:0.12 alpha:1];
    choose.configuration = cfg;
    [choose addTarget:self action:@selector(chooseGame) forControlEvents:UIControlEventTouchUpInside];
    [stack addArrangedSubview:choose];
    self.gameStatus = [[UILabel alloc] init];
    self.gameStatus.textColor = UIColor.whiteColor;
    self.gameStatus.numberOfLines = 0;
    self.gameStatus.font = [UIFont systemFontOfSize:15];
    self.gameStatus.text = @"Escolha uma pasta contendo eboot.bin, sce_module e sce_sys. Somente leitura; nenhuma execução.";
    [stack addArrangedSubview:self.gameStatus];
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
- (void)chooseGame {
    UIDocumentPickerViewController *picker = [[UIDocumentPickerViewController alloc] initForOpeningContentTypes:@[UTTypeFolder] asCopy:NO];
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}
static NSData *readPrefix(NSURL *url, NSUInteger max, NSError **error) {
    NSFileHandle *h = [NSFileHandle fileHandleForReadingFromURL:url error:error];
    if (!h) return nil;
    NSData *d = [h readDataUpToLength:max error:error];
    [h closeAndReturnError:nil];
    return d;
}
static NSString *inspectFolder(NSURL *root) {
    BOOL scope = [root startAccessingSecurityScopedResource];
    @try {
        NSArray<NSString *> *names = @[@"eboot.bin",@"sce_module/libc.prx",@"sce_module/libSceFios2.prx"];
        for(NSString *name in names) {
            NSError *err = nil;
            NSData *d = readPrefix([root URLByAppendingPathComponent:name],4,&err);
            if(!d) return [NSString stringWithFormat:@"Não foi possível ler %@. %@",name,err.localizedDescription ?: @""];
            if(!g3_self_magic(d.bytes,d.length)) return [NSString stringWithFormat:@"Cabeçalho SELF não reconhecido: %@",name];
        }
        NSError *err = nil;
        NSData *sfo = readPrefix([root URLByAppendingPathComponent:@"sce_sys/param.sfo"],1024*1024+1,&err);
        G3Metadata metadata;
        if(!sfo || sfo.length>1024*1024 || !g3_parse_sfo(sfo.bytes,sfo.length,&metadata))
            return @"param.sfo ausente, inválido ou incompatível.";
        NSString *title = [NSString stringWithUTF8String:metadata.title_id];
        NSString *version = [NSString stringWithUTF8String:metadata.version];
        BOOL known = [@[@"CUSA01623",@"CUSA01715"] containsObject:title];
        return [NSString stringWithFormat:@"Estrutura básica: OK\nEdição: %@\nVersão: %@\nSELF: 3 cabeçalhos reconhecidos\n%@\nAinda não valida integridade, descriptografia nem executa o jogo.",title,version,known?@"ID presente nas referências da base":@"ID não confirmado para GOW3"];
    } @finally { if(scope) [root stopAccessingSecurityScopedResource]; }
}
- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    NSURL *root = urls.firstObject;
    if(!root) return;
    self.gameStatus.text = @"Lendo os cabeçalhos...";
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED,0), ^{
        NSString *result = inspectFolder(root);
        dispatch_async(dispatch_get_main_queue(), ^{ self.gameStatus.text = result; });
    });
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
