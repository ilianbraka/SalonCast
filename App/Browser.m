#import "Browser.h"
@import WebKit;
#import <GoogleCast/GoogleCast.h>

static NSString *const Demo = @"https://media.w3.org/2010/05/bunny/trailer.mp4";
static NSString *const Marker = @"savedPlaybackMarker";

@interface Browser () <WKUIDelegate, WKNavigationDelegate, WKScriptMessageHandler, UITextFieldDelegate, GCKRequestDelegate>
@property(nonatomic,strong) WKWebView *web;
@property(nonatomic,strong) UITextField *address;
@property(nonatomic,strong) UILabel *status;
@property(nonatomic,strong) UIBarButtonItem *sourcesButton;
@property(nonatomic,strong) NSMutableArray<NSDictionary *> *sources;
@property(nonatomic,strong) NSMutableSet<GCKRequest *> *playRequests;
@property(nonatomic,strong) UIButton *demoButton;
@end

@implementation Browser
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"SalonCast";
    self.view.backgroundColor = UIColor.systemBackgroundColor;
    self.sources = [NSMutableArray array];
    self.playRequests = [NSMutableSet set];
    GCKUICastButton *cast = [[GCKUICastButton alloc] initWithFrame:CGRectMake(0,0,44,44)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:cast];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[UIImage systemImageNamed:@"ellipsis.circle"] menu:[self menu]];
    self.navigationItem.leftBarButtonItem.accessibilityLabel = @"Options de lecture";

    self.address = [UITextField new];
    self.address.placeholder = @"Adresse du site ou de la vidéo";
    self.address.borderStyle = UITextBorderStyleRoundedRect;
    self.address.keyboardType = UIKeyboardTypeURL;
    self.address.returnKeyType = UIReturnKeyGo;
    self.address.clearButtonMode = UITextFieldViewModeWhileEditing;
    self.address.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.address.autocorrectionType = UITextAutocorrectionTypeNo;
    self.address.delegate = self;
    self.status = [UILabel new];
    self.status.font = [UIFont preferredFontForTextStyle:UIFontTextStyleFootnote];
    self.status.textColor = UIColor.secondaryLabelColor;
    self.status.numberOfLines = 0;
    self.status.text = @"Collez une adresse ou essayez la vidéo de démonstration dans le menu.";
    [self.status setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisVertical];

    WKWebViewConfiguration *config = [WKWebViewConfiguration new];
    config.allowsInlineMediaPlayback = YES;
    config.preferences.javaScriptCanOpenWindowsAutomatically = NO;
    NSString *script = [self resource:@"media" extension:@"js"];
    WKContentWorld *world = WKContentWorld.defaultClientWorld;
    [config.userContentController addScriptMessageHandler:self contentWorld:world name:@"media"];
    [config.userContentController addScriptMessageHandler:self contentWorld:world name:@"overlay"];
    [config.userContentController addUserScript:[[WKUserScript alloc] initWithSource:script injectionTime:WKUserScriptInjectionTimeAtDocumentEnd forMainFrameOnly:NO inContentWorld:world]];
    self.web = [[WKWebView alloc] initWithFrame:CGRectZero configuration:config];
    self.web.navigationDelegate = self;
    self.web.UIDelegate = self;
    self.web.allowsBackForwardNavigationGestures = YES;
    UIButtonConfiguration *demoStyle = UIButtonConfiguration.tintedButtonConfiguration;
    demoStyle.title = @"Essayer sur ma TV";
    demoStyle.subtitle = @"Big Buck Bunny · Bande-annonce";
    demoStyle.image = [UIImage systemImageNamed:@"play.rectangle"];
    demoStyle.imagePadding = 12;
    self.demoButton = [UIButton buttonWithConfiguration:demoStyle primaryAction:nil];
    [self.demoButton addTarget:self action:@selector(demo) forControlEvents:UIControlEventTouchUpInside];
    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[self.address,self.status,self.demoButton,self.web]];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 8;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];
    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:safe.topAnchor constant:8],
        [stack.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:12],
        [stack.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-12],
        [self.address.heightAnchor constraintGreaterThanOrEqualToConstant:44]
    ]];
    self.sourcesButton = [[UIBarButtonItem alloc] initWithTitle:@"Vidéos (0)" style:UIBarButtonItemStylePlain target:self action:@selector(showSources)];
    UIBarButtonItem *controls = [[UIBarButtonItem alloc] initWithTitle:@"Lecture TV" style:UIBarButtonItemStylePlain target:self action:@selector(controls)];
    UIBarButtonItem *back = [[UIBarButtonItem alloc] initWithImage:[UIImage systemImageNamed:@"chevron.backward"] style:UIBarButtonItemStylePlain target:self action:@selector(back)];
    back.accessibilityLabel = @"Page précédente";
    self.toolbarItems = @[back,[UIBarButtonItem flexibleSpaceItem],self.sourcesButton,[UIBarButtonItem flexibleSpaceItem],controls];
    [self.navigationController setToolbarHidden:NO animated:NO];
    self.address.enabled = NO;
    [WKContentRuleListStore.defaultStore compileContentRuleListForIdentifier:@"SalonCastDomains-v1" encodedContentRuleList:[self resource:@"filters" extension:@"json"] completionHandler:^(WKContentRuleList *rules, NSError *error) {
        if (rules) [config.userContentController addContentRuleList:rules];
        else self.status.text = @"Filtre de domaines indisponible. Le blocage des nouvelles fenêtres reste actif.";
        self.address.enabled = YES;
        [self receiveSharedURL];
    }];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(receiveSharedURL) name:@"SalonCastSharedURL" object:nil];
}
- (void)receiveSharedURL {
    NSString *shared = [NSUserDefaults.standardUserDefaults stringForKey:@"incomingURL"];
    if (!shared || !self.address.enabled) return;
    [NSUserDefaults.standardUserDefaults removeObjectForKey:@"incomingURL"];
    self.address.text = shared;
    [self textFieldShouldReturn:self.address];
}
- (void)demo {
    [self choose:@{@"url":Demo,@"type":@"video/mp4",@"label":@"Big Buck Bunny"}];
}
- (NSString *)resource:(NSString *)name extension:(NSString *)ext {
    NSURL *url = [NSBundle.mainBundle URLForResource:name withExtension:ext];
    return [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:nil];
}
- (void)back { if (self.web.canGoBack) [self.web goBack]; }
- (UIMenu *)menu {
    return [UIMenu menuWithChildren:@[
        [UIAction actionWithTitle:@"Masquer un panneau sur la page" image:[UIImage systemImageNamed:@"eye.slash"] identifier:nil handler:^(__kindof UIAction *a) {
            [self.web evaluateJavaScript:@"globalThis.pickOverlay()" inFrame:nil inContentWorld:WKContentWorld.defaultClientWorld completionHandler:^(id result, NSError *error) {
                self.status.text = error ? @"Ouvrez d’abord une page." : @"Touchez le panneau à masquer. Rechargez la page pour le rétablir.";
            }];
        }],
        [UIAction actionWithTitle:@"Recharger la page" image:[UIImage systemImageNamed:@"arrow.clockwise"] identifier:nil handler:^(__kindof UIAction *a) { [self.web reload]; }],
        [UIAction actionWithTitle:@"Essayer Big Buck Bunny" image:[UIImage systemImageNamed:@"film"] identifier:nil handler:^(__kindof UIAction *a) {
            [self demo];
        }],
        [UIAction actionWithTitle:@"Mémoriser ce passage TV" image:[UIImage systemImageNamed:@"bookmark"] identifier:nil handler:^(__kindof UIAction *a) { [self mark]; }],
        [UIAction actionWithTitle:@"Reprendre au repère" image:[UIImage systemImageNamed:@"play.circle"] identifier:nil handler:^(__kindof UIAction *a) {
            NSDictionary *m = [NSUserDefaults.standardUserDefaults dictionaryForKey:Marker];
            if (m) [self cast:m append:NO at:[m[@"position"] doubleValue]];
            else self.status.text = @"Pendant la lecture TV, choisissez « Mémoriser ce passage TV ».";
        }],
        [UIAction actionWithTitle:@"Effacer le repère" image:[UIImage systemImageNamed:@"trash"] identifier:nil handler:^(__kindof UIAction *a) {
            [NSUserDefaults.standardUserDefaults removeObjectForKey:Marker];
            self.status.text = @"Repère effacé.";
        }]
    ]];
}
- (BOOL)textFieldShouldReturn:(UITextField *)field {
    NSString *input = [field.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (!input.length) return NO;
    NSURL *url = [NSURL URLWithString:[input containsString:@"://"] ? input : [@"https://" stringByAppendingString:input]];
    if (![self valid:url]) { self.status.text = @"Saisissez une adresse HTTPS valide."; return NO; }
    [field resignFirstResponder];
    NSString *type = @{@"m3u8":@"application/x-mpegURL",@"mp4":@"video/mp4",@"m4v":@"video/mp4",@"webm":@"video/webm"}[url.pathExtension.lowercaseString];
    if (type) [self choose:@{@"url":url.absoluteString,@"type":type,@"label":url.lastPathComponent}];
    else [self.web loadRequest:[NSURLRequest requestWithURL:url]];
    return YES;
}
- (BOOL)valid:(NSURL *)url {
    return [url.scheme.lowercaseString isEqual:@"https"] && url.host.length && !url.user && !url.password;
}
- (void)webView:(WKWebView *)web decidePolicyForNavigationAction:(WKNavigationAction *)action decisionHandler:(void (^)(WKNavigationActionPolicy))reply {
    if (!action.targetFrame) { self.status.text = @"Nouvelle fenêtre bloquée."; reply(WKNavigationActionPolicyCancel); return; }
    NSURL *url = action.request.URL;
    BOOL allowed = [self valid:url] || (!action.targetFrame.mainFrame && [@[@"about",@"blob",@"data"] containsObject:url.scheme]);
    reply(allowed ? WKNavigationActionPolicyAllow : WKNavigationActionPolicyCancel);
}
- (void)webView:(WKWebView *)web didCommitNavigation:(WKNavigation *)navigation {
    self.demoButton.hidden = YES;
    self.address.text = web.URL.absoluteString;
    [self.sources removeAllObjects];
    self.sourcesButton.title = @"Vidéos (0)";
    self.status.text = @"Lancez une vidéo sur la page, puis touchez Vidéos.";
}
- (void)webView:(WKWebView *)web didFailProvisionalNavigation:(WKNavigation *)nav withError:(NSError *)error {
    if (error.code != NSURLErrorCancelled) self.status.text = error.localizedDescription;
}
- (void)webView:(WKWebView *)web didFailNavigation:(WKNavigation *)nav withError:(NSError *)error {
    if (error.code != NSURLErrorCancelled) self.status.text = error.localizedDescription;
}
- (void)userContentController:(WKUserContentController *)controller didReceiveScriptMessage:(WKScriptMessage *)message {
    if ([message.name isEqual:@"overlay"]) {
        self.status.text = [message.body boolValue] ? @"Panneau masqué." : @"Aucun panneau flottant trouvé à cet endroit.";
        return;
    }
    if (![message.body isKindOfClass:NSDictionary.class] || self.sources.count >= 100) return;
    NSDictionary *s = message.body;
    if (![s[@"url"] isKindOfClass:NSString.class] || ![s[@"type"] isKindOfClass:NSString.class] || ![s[@"label"] isKindOfClass:NSString.class]) return;
    if (![self valid:[NSURL URLWithString:s[@"url"]]]) return;
    for (NSDictionary *existing in self.sources) if ([existing[@"url"] isEqual:s[@"url"]]) return;
    [self.sources addObject:s];
    self.sourcesButton.title = [NSString stringWithFormat:@"Vidéos (%lu)",(unsigned long)self.sources.count];
}
- (NSString *)name:(NSDictionary *)s {
    NSURL *url = [NSURL URLWithString:s[@"url"]];
    return [s[@"label"] length] ? s[@"label"] : (url.lastPathComponent.length ? url.lastPathComponent : url.host);
}
- (void)showSources {
    if (!self.sources.count) {
        self.status.text = @"Aucun flux détecté. Lancez le lecteur du site ou collez une adresse MP4 ou HLS directe.";
        return;
    }
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Vidéos détectées" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    for (NSDictionary *s in self.sources) {
        NSString *title = [NSString stringWithFormat:@"%@ · %@",[self name:s],[NSURL URLWithString:s[@"url"]].host];
        [sheet addAction:[UIAlertAction actionWithTitle:title style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) { [self choose:s]; }]];
    }
    [self presentSheet:sheet];
}
- (void)presentSheet:(UIAlertController *)sheet {
    [sheet addAction:[UIAlertAction actionWithTitle:@"Annuler" style:UIAlertActionStyleCancel handler:nil]];
    sheet.popoverPresentationController.barButtonItem = self.sourcesButton;
    [self presentViewController:sheet animated:YES completion:nil];
}
- (void)choose:(NSDictionary *)s {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:[self name:s] message:[NSURL URLWithString:s[@"url"]].host preferredStyle:UIAlertControllerStyleActionSheet];
    [sheet addAction:[UIAlertAction actionWithTitle:@"Lire maintenant" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) { [self cast:s append:NO at:0]; }]];
    [sheet addAction:[UIAlertAction actionWithTitle:@"Ajouter à la file TV" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) { [self cast:s append:YES at:0]; }]];
    [self presentSheet:sheet];
}
- (GCKRemoteMediaClient *)client { return GCKCastContext.sharedInstance.sessionManager.currentCastSession.remoteMediaClient; }
- (void)controls {
    if (self.client.mediaStatus.mediaInformation) [GCKCastContext.sharedInstance presentDefaultExpandedMediaControls];
    else self.status.text = @"Connectez le Chromecast avec l’icône Cast et envoyez une vidéo.";
}
- (void)cast:(NSDictionary *)s append:(BOOL)append at:(NSTimeInterval)position {
    GCKRemoteMediaClient *client = self.client;
    if (!client) { self.status.text = @"Touchez l’icône Cast en haut à droite, choisissez votre TV puis relancez la vidéo."; return; }
    GCKMediaInformationBuilder *info = [[GCKMediaInformationBuilder alloc] initWithContentURL:[NSURL URLWithString:s[@"url"]]];
    info.contentType = s[@"type"];
    GCKMediaMetadata *metadata = [[GCKMediaMetadata alloc] initWithMetadataType:GCKMediaMetadataTypeGeneric];
    [metadata setString:[self name:s] forKey:kGCKMetadataKeyTitle];
    info.metadata = metadata;
    GCKMediaQueueItemBuilder *item = [[GCKMediaQueueItemBuilder alloc] initWithMediaQueueItem:nil];
    item.mediaInformation = [info build];
    item.autoplay = YES;
    GCKRequest *request;
    if (append && client.mediaStatus.mediaInformation) {
        request = [client queueInsertItem:[item build] beforeItemWithID:kGCKMediaQueueInvalidItemID];
    } else {
        GCKMediaQueueDataBuilder *queue = [[GCKMediaQueueDataBuilder alloc] initWithQueueType:GCKMediaQueueTypeGeneric];
        queue.items = @[[item build]];
        if (position > 0) queue.startTime = position;
        GCKMediaLoadRequestDataBuilder *load = [GCKMediaLoadRequestDataBuilder new];
        load.queueData = [queue build];
        request = [client loadMediaWithLoadRequestData:[load build]];
        [self.playRequests addObject:request];
    }
    request.delegate = self;
    self.status.text = @"Demande envoyée au Chromecast…";
}
- (void)requestDidComplete:(GCKRequest *)request {
    if ([self.playRequests containsObject:request]) {
        [self.playRequests removeObject:request];
        [self.web pauseAllMediaPlaybackWithCompletionHandler:^{}];
        self.status.text = @"Lecture envoyée. Touchez Lecture TV pour la contrôler.";
    } else self.status.text = @"Vidéo ajoutée à la file TV.";
}
- (void)request:(GCKRequest *)request didFailWithError:(GCKError *)error {
    [self.playRequests removeObject:request];
    self.status.text = [NSString stringWithFormat:@"Échec Cast (%@). Vérifiez l’accès au flux et son format.",error.localizedDescription];
}
- (void)request:(GCKRequest *)request didAbortWithReason:(GCKRequestAbortReason)reason {
    [self.playRequests removeObject:request];
    self.status.text = @"Demande Cast interrompue.";
}
- (void)mark {
    GCKRemoteMediaClient *client = self.client;
    GCKMediaInformation *info = client.mediaStatus.mediaInformation;
    NSURL *url = info.contentURL ?: [NSURL URLWithString:info.contentID ?: @""];
    if (![self valid:url] || info.streamType == GCKMediaStreamTypeLive) { self.status.text = @"Lancez une vidéo à la demande sur la TV pour y placer un repère."; return; }
    NSTimeInterval position = client.approximateStreamPosition;
    if (!isfinite(position) || position < 0) return;
    NSDictionary *m = @{@"url":url.absoluteString,@"type":info.contentType ?: @"video/mp4",@"position":@(position),@"label":[info.metadata stringForKey:kGCKMetadataKeyTitle] ?: @""};
    [NSUserDefaults.standardUserDefaults setObject:m forKey:Marker];
    self.status.text = [NSString stringWithFormat:@"Repère mémorisé à %ld min %02ld s.",(long)position/60,(long)position%60];
}
@end
