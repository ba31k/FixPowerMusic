#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <dlfcn.h>

// stock calls CABackingStoreCollectBlocking here and it sleeps on main for 1s

static void (*collect)(CFTimeInterval);
static NSUInteger gen;

static BOOL background(id self) {
    return ((NSInteger (*)(id, SEL))objc_msgSend)(self, @selector(applicationState)) == 2;
}

static void collectBackingStores(id self, SEL _cmd) {
    [CATransaction flush];
    collect(CACurrentMediaTime());

    NSUInteger g = ++gen;
    static const double delays[] = {0.1, 0.3, 0.7, 1.5};
    for (int i = 0; i < 4; i++) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delays[i] * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            if (g != gen || !background(self)) return;
            collect(CACurrentMediaTime());
            [CATransaction flush];
        });
    }
}

__attribute__((constructor)) static void init(void) {
    Class c = objc_getClass("_UISceneLifecycleMultiplexer");
    Method m = class_getInstanceMethod(c, sel_registerName("collectBackingStores"));
    collect = (void (*)(CFTimeInterval))dlsym(RTLD_DEFAULT, "CABackingStoreCollect");
    if (!m || !collect || ![c instancesRespondToSelector:@selector(applicationState)]) return;
    method_setImplementation(m, (IMP)collectBackingStores);
}
