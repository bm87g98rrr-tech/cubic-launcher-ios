#import <WebKit/WebKit.h>
#import "CubicTheme.h"
#import "HostManagerBridge.h"
#import "LauncherMenuViewController.h"
#import "LauncherNewsViewController.h"
#import "LauncherPreferences.h"
#import "UIKit+hook.h"
#import "config.h"
#import "utils.h"

@interface LauncherNewsViewController()<WKNavigationDelegate>
@end

@implementation LauncherNewsViewController
WKWebView *webView;
UIEdgeInsets insets;

- (id)init {
    self = [super init];
    self.title = localize(@"News", nil);
    return self;
}

- (NSString *)imageName {
    return @"MenuNews";
}

- (NSString *)buildDashboardHTML {
    BOOL jitActive = isJITEnabled(false);
    NSString *jitLabel = jitActive ? @"JIT Активен" : @"Ожидает JIT";
    NSString *jitColor = jitActive ? @"#22c55e" : @"#eab308";
    NSString *jitBadgeBg = jitActive ? @"rgba(34,197,94,0.12)" : @"rgba(234,179,8,0.12)";

    NSString *model = [HostManager GetModelName] ?: @"iOS Device";
    NSString *osVer = UIDevice.currentDevice.completeOSVersion ?: UIDevice.currentDevice.systemVersion;
    NSUInteger totalRamMB = (NSUInteger)(NSProcessInfo.processInfo.physicalMemory >> 20);
    NSUInteger cpuCores = NSProcessInfo.processInfo.activeProcessorCount;

    int allocMem = getPrefBool(@"java.auto_ram")
        ? (int)roundf(totalRamMB * (getEntitlementValue(@"com.apple.private.memorystatus") ? 0.4f : 0.25f))
        : (int)getPrefInt(@"java.allocated_memory");

    NSString *renderer = getPrefObject(@"video.renderer") ?: @"auto";
    NSInteger resolution = getPrefInt(@"video.resolution");
    BOOL turboGC = getPrefBool(@"java.cubic_turbo_gc");
    BOOL autoOpt = getPrefBool(@"video.cubic_auto_optimize");

    return [NSString stringWithFormat:
        @"<!DOCTYPE html><html><head><meta charset='utf-8'>"
        "<meta name='viewport' content='width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no'>"
        "<style>"
        ":root{--bg-main:#0a0a0a;--bg-card:#111113;--bg-surface:#18181a;--text:#f4f4f5;--muted:#a1a1aa;--dim:#71717a;--border:rgba(255,255,255,0.08);--green:#22c55e;--blue:#60a5fa;}"
        "*{box-sizing:border-box;margin:0;padding:0;-webkit-user-select:none;}"
        "body{background:var(--bg-main);color:var(--text);font-family:-apple-system,BlinkMacSystemFont,'SF Pro Display',system-ui,sans-serif;padding:20px 18px 40px;line-height:1.5;}"
        ".hero{background:linear-gradient(135deg,#141417 0%%,#0a0a0a 100%%);border:1px solid var(--border);border-radius:10px;padding:18px;margin-bottom:14px;}"
        ".hero-top{display:flex;align-items:center;justify-content:space-between;gap:10px;margin-bottom:10px;}"
        ".brand{display:flex;align-items:center;gap:10px;font-size:18px;font-weight:700;letter-spacing:-0.02em;}"
        ".cube{width:28px;height:28px;border-radius:6px;background:#ffffff;color:#0a0a0a;display:flex;align-items:center;justify-content:center;font-weight:800;font-size:15px;}"
        ".badge{font-size:12px;font-weight:600;padding:4px 10px;border-radius:999px;border:1px solid var(--border);white-space:nowrap;}"
        ".sub{color:var(--muted);font-size:13px;}"
        ".grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(145px,1fr));gap:10px;margin-bottom:14px;}"
        ".card{background:var(--bg-card);border:1px solid var(--border);border-radius:8px;padding:13px 14px;}"
        ".k{color:var(--dim);font-size:11px;text-transform:uppercase;letter-spacing:0.06em;margin-bottom:4px;}"
        ".v{font-size:15px;font-weight:600;color:var(--text);word-break:break-word;}"
        ".v.ok{color:var(--green);}"
        ".section{background:var(--bg-card);border:1px solid var(--border);border-radius:8px;padding:16px;margin-bottom:12px;}"
        ".section h2{font-size:14px;font-weight:700;margin-bottom:10px;color:var(--text);}"
        ".list{list-style:none;display:flex;flex-direction:column;gap:8px;font-size:13px;color:var(--muted);}"
        ".list li{display:flex;align-items:flex-start;gap:8px;}"
        ".dot{width:6px;height:6px;border-radius:50%%;background:var(--green);margin-top:7px;flex-shrink:0;}"
        ".links{display:flex;flex-wrap:wrap;gap:8px;margin-top:12px;}"
        ".btn{display:inline-block;padding:8px 14px;border-radius:6px;font-size:13px;font-weight:600;text-decoration:none;border:1px solid var(--border);}"
        ".btn-primary{background:#ffffff;color:#0a0a0a;border-color:#ffffff;}"
        ".btn-secondary{background:var(--bg-surface);color:var(--text);}"
        "</style></head><body>"
        "<div class='hero'>"
        "<div class='hero-top'>"
        "<div class='brand'><div class='cube'>C</div><span>CubicLauncher iOS</span></div>"
        "<div class='badge' style='color:%@;background:%@;'>%@</div>"
        "</div>"
        "<div class='sub'>Оптимизированный Minecraft: Java Edition лаунчер в стиле CubicLauncher PC с поддержкой JIT, Metal/MobileGlues и модов Modrinth/CurseForge.</div>"
        "</div>"
        "<div class='grid'>"
        "<div class='card'><div class='k'>Устройство</div><div class='v'>%@</div></div>"
        "<div class='card'><div class='k'>Система / CPU</div><div class='v'>%@ (%lu ядер)</div></div>"
        "<div class='card'><div class='k'>ОЗУ / JVM Heap</div><div class='v'>%lu МБ / %d МБ</div></div>"
        "<div class='card'><div class='k'>Графика</div><div class='v'>%@ · %ld%%</div></div>"
        "<div class='card'><div class='k'>Cubic Turbo GC</div><div class='v %@'>%@</div></div>"
        "<div class='card'><div class='k'>Авто-оптимизация</div><div class='v %@'>%@</div></div>"
        "</div>"
        "<div class='section'>"
        "<h2>Как запускать с JIT</h2>"
        "<ul class='list'>"
        "<li><span class='dot'></span><span><b>iOS 17.4 — iOS 26 (iloader / SideStore):</b> установите StikDebug, при нажатии «Играть» лаунчер автоматически откроет StikDebug и подключит JIT.</span></li>"
        "<li><span class='dot'></span><span><b>TrollStore (.tipa):</b> включите URL Scheme в настройках TrollStore — JIT активируется автоматически без ПК.</span></li>"
        "<li><span class='dot'></span><span><b>Максимум FPS:</b> установите Sodium + Lithium + ImmediatelyFast (Fabric) через раздел «Профили» → «+».</span></li>"
        "</ul>"
        "<div class='links'>"
        "<a class='btn btn-primary' href='https://modrinth.com/mods?f=categories:optimization'>Моды оптимизации (Modrinth)</a>"
        "<a class='btn btn-secondary' href='https://cubiclauncher.org'>CubicLauncher PC</a>"
        "</div>"
        "</div>"
        "</body></html>",
        jitColor, jitBadgeBg, jitLabel,
        model, osVer, (unsigned long)cpuCores,
        (unsigned long)totalRamMB, allocMem,
        renderer, (long)resolution,
        turboGC ? @"ok" : @"", turboGC ? @"Включён (G1GC)" : @"Выключен",
        autoOpt ? @"ok" : @"", autoOpt ? @"Включена" : @"Выключена"
    ];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.view.backgroundColor = [CubicTheme bgMain];

    CGSize size = CGSizeMake(self.view.frame.size.width, self.view.frame.size.height);
    insets = UIApplication.sharedApplication.windows.firstObject.safeAreaInsets;

    WKWebViewConfiguration *webConfig = [[WKWebViewConfiguration alloc] init];
    webView = [[WKWebView alloc] initWithFrame:self.view.frame configuration:webConfig];
    webView.autoresizingMask = UIViewAutoresizingFlexibleHeight | UIViewAutoresizingFlexibleWidth;
    webView.translatesAutoresizingMaskIntoConstraints = NO;
    webView.navigationDelegate = self;
    webView.opaque = NO;
    webView.backgroundColor = [CubicTheme bgMain];
    webView.scrollView.backgroundColor = [CubicTheme bgMain];
    [self adjustWebViewForSize:size];
    webView.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    [webView.scrollView setShowsHorizontalScrollIndicator:NO];
    [webView loadHTMLString:[self buildDashboardHTML] baseURL:nil];
    [self.view addSubview:webView];

    if(!isJailbroken && getPrefBool(@"warnings.limited_ram_warn") && (roundf(NSProcessInfo.processInfo.physicalMemory / 0x1000000) < 3900)) {
        // "This device has a limited amount of memory available."
        [self showWarningAlert:@"limited_ram" hasPreference:YES exitWhenCompleted:NO];
    }

    self.navigationItem.leftBarButtonItem = self.splitViewController.displayModeButtonItem;
    self.navigationItem.rightBarButtonItem = [sidebarViewController drawAccountButton];
    self.navigationItem.leftItemsSupplementBackButton = true;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (webView) {
        [webView loadHTMLString:[self buildDashboardHTML] baseURL:nil];
    }
}

-(void)showWarningAlert:(NSString *)key hasPreference:(BOOL)isPreferenced exitWhenCompleted:(BOOL)shouldExit {
    UIAlertController *warning = [UIAlertController
                                      alertControllerWithTitle:localize([NSString stringWithFormat:@"login.warn.title.%@", key], nil)
                                      message:localize([NSString stringWithFormat:@"login.warn.message.%@", key], nil)
                                      preferredStyle:UIAlertControllerStyleAlert];

    UIAlertAction *action;
    if(isPreferenced) {
        action = [UIAlertAction actionWithTitle:localize(@"OK", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * action) {
            setPrefBool([NSString stringWithFormat:@"warnings.%@_warn", key], NO);
        }];
    } else if(shouldExit) {
        action = [UIAlertAction actionWithTitle:localize(@"OK", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * action) {
            [UIApplication.sharedApplication performSelector:@selector(suspend)];
            usleep(100*1000);
            exit(0);
        }];
    } else {
        action = [UIAlertAction actionWithTitle:localize(@"OK", nil) style:UIAlertActionStyleCancel handler:nil];
    }
    warning.popoverPresentationController.sourceView = self.view;
    warning.popoverPresentationController.sourceRect = self.view.bounds;
    [warning addAction:action];
    [self presentViewController:warning animated:YES completion:nil];
}

-(void)scrollViewDidScroll:(UIScrollView *)scrollView
{
    if (scrollView.contentOffset.x > 0)
        scrollView.contentOffset = CGPointMake(0, scrollView.contentOffset.y);
}

- (void)viewWillTransitionToSize:(CGSize)size withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator
{
    [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator];
    [self adjustWebViewForSize:size];
}

- (void)adjustWebViewForSize:(CGSize)size {
    BOOL isPortrait = size.height > size.width;
    if (isPortrait) {
        webView.scrollView.contentInset = UIEdgeInsetsMake(self.navigationController.navigationBar.frame.size.height + insets.top, 0, self.navigationController.navigationBar.frame.size.height + insets.bottom, 0);
    } else {
        webView.scrollView.contentInset = UIEdgeInsetsMake(self.navigationController.navigationBar.frame.size.height, 0, self.navigationController.navigationBar.frame.size.height, 0);
    }
}

- (void)webView:(WKWebView *)webView
decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction
decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
     if (navigationAction.navigationType == WKNavigationTypeLinkActivated) {
        openLink(self, navigationAction.request.URL);
        decisionHandler(WKNavigationActionPolicyCancel);
        return;
    }
    decisionHandler(WKNavigationActionPolicyAllow);
}

@end
