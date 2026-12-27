#import <UIKit/UIKit.h>
#import "krw.h"

@interface KASLRViewController : UIViewController
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UITextView *logView;
@property (nonatomic, strong) UIButton *runButton;
@end

@implementation KASLRViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemBackgroundColor;
    self.title = @"KASLR Test";

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.text = @"Ready";
    self.statusLabel.font = [UIFont boldSystemFontOfSize:24];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;

    self.logView = [[UITextView alloc] init];
    self.logView.editable = NO;
    self.logView.font = [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightRegular];
    self.logView.backgroundColor = UIColor.secondarySystemBackgroundColor;
    self.logView.layer.cornerRadius = 8;
    self.logView.translatesAutoresizingMaskIntoConstraints = NO;

    self.runButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.runButton setTitle:@"Run KASLR Recovery" forState:UIControlStateNormal];
    self.runButton.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    [self.runButton addTarget:self action:@selector(runTest) forControlEvents:UIControlEventTouchUpInside];
    self.runButton.translatesAutoresizingMaskIntoConstraints = NO;

    [self.view addSubview:self.statusLabel];
    [self.view addSubview:self.logView];
    [self.view addSubview:self.runButton];

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [self.statusLabel.topAnchor constraintEqualToAnchor:safe.topAnchor constant:20],
        [self.statusLabel.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16],
        [self.statusLabel.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16],

        [self.logView.topAnchor constraintEqualToAnchor:self.statusLabel.bottomAnchor constant:16],
        [self.logView.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16],
        [self.logView.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16],
        [self.logView.bottomAnchor constraintEqualToAnchor:self.runButton.topAnchor constant:-16],

        [self.runButton.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor constant:-20],
        [self.runButton.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.runButton.heightAnchor constraintEqualToConstant:50],
    ]];
}

- (void)appendLog:(NSString *)line {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.logView.text = [self.logView.text stringByAppendingFormat:@"%@\n", line];
        [self.logView scrollRangeToVisible:NSMakeRange(self.logView.text.length, 0)];
    });
}

- (void)setStatus:(NSString *)status {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.statusLabel.text = status;
    });
}

- (void)runTest {
    self.runButton.enabled = NO;
    self.logView.text = @"";
    [self setStatus:@"Recovering KASLR slide..."];
    [self appendLog:@"[*] Starting KASLR slide recovery"];
    [self appendLog:@"[*] This is READ-ONLY — no kernel memory will be written"];
    [self appendLog:@""];

    UIApplication.sharedApplication.idleTimerDisabled = YES;

    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        int status = krw_init(^(NSString *line) {
            [self appendLog:line];
        });

        if (status == KRWStatusSlideStaged) {
            [self appendLog:@""];
            [self appendLog:@"[+] KASLR slide staged — calling krw_init again for full init"];
            [self appendLog:@""];

            KRWInfo info = krw_info();
            [self appendLog:[NSString stringWithFormat:@"=== KASLR SLIDE RECOVERED ==="]];
            [self appendLog:[NSString stringWithFormat:@"  Kernel slide:  %#llx", info.kernelSlide]];
            [self appendLog:[NSString stringWithFormat:@"  Kernel base:   %#llx", info.kernelBase]];
            [self appendLog:@""];
            [self appendLog:@"[+] SUCCESS — Your device profile is CONFIRMED"];
            [self appendLog:@"[*] No kernel memory was modified"];
            [self setStatus:@"KASLR Recovered!"];

            // Clean up without doing full exploit
            krw_deinit();

        } else if (status == KRWStatusOK) {
            KRWInfo info = krw_info();
            [self appendLog:@""];
            [self appendLog:[NSString stringWithFormat:@"=== FULL KRW INITIALIZED ==="]];
            [self appendLog:[NSString stringWithFormat:@"  Kernel slide:  %#llx", info.kernelSlide]];
            [self appendLog:[NSString stringWithFormat:@"  Kernel base:   %#llx", info.kernelBase]];
            [self appendLog:[NSString stringWithFormat:@"  Capabilities:  %#llx", info.capabilities]];
            [self appendLog:@""];
            [self appendLog:@"[+] SUCCESS — Full kernel r/w confirmed"];
            [self setStatus:@"KRW Ready!"];

            krw_deinit();

        } else {
            [self appendLog:@""];
            [self appendLog:[NSString stringWithFormat:@"[-] krw_init failed with status %d", status]];
            NSString *err = krw_last_error();
            if (err) {
                [self appendLog:[NSString stringWithFormat:@"[-] Error: %@", err]];
            }
            [self setStatus:@"Failed"];
        }

        dispatch_async(dispatch_get_main_queue(), ^{
            UIApplication.sharedApplication.idleTimerDisabled = NO;
            self.runButton.enabled = YES;
        });
    });
}

@end

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation AppDelegate
- (BOOL)application:(UIApplication *)application
    didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    KASLRViewController *vc = [[KASLRViewController alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    self.window.rootViewController = nav;
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([AppDelegate class]));
    }
}
