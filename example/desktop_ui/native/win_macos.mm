#import <Cocoa/Cocoa.h>
#include <cstdio>

extern "C" {
    void* evon_win_crear(const char* titulo, int64_t ancho, int64_t alto) {
        fprintf(stderr, "[C++] 1. Entrando a evon_win_crear (titulo=%p, w=%lld, h=%lld)\n", titulo, ancho, alto);
        @autoreleasepool {
            [NSApplication sharedApplication];
            [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];

            const char* safe_title = titulo ? titulo : "Evon";
            NSRect rect = NSMakeRect(0, 0, ancho > 0 ? ancho : 480, alto > 0 ? alto : 260);
            NSUInteger style = NSWindowStyleMaskTitled |
                               NSWindowStyleMaskClosable |
                               NSWindowStyleMaskMiniaturizable |
                               NSWindowStyleMaskResizable;

            NSWindow* win = [[NSWindow alloc] initWithContentRect:rect
                                                        styleMask:style
                                                          backing:NSBackingStoreBuffered
                                                            defer:NO];
            [win setReleasedWhenClosed:NO];
            [win setTitle:[NSString stringWithUTF8String:safe_title]];
            [win center];
            void* res = (__bridge_retained void*)win;
            fprintf(stderr, "[C++] 2. Ventana creada: %p\n", res);
            return res;
        }
    }

    void evon_win_texto(void* win_ptr, const char* msg, int64_t x, int64_t y, int64_t w, int64_t h) {
        fprintf(stderr, "[C++] 3. Entrando a evon_win_texto (win=%p, msg=%p)\n", win_ptr, msg);
        @autoreleasepool {
            if (!win_ptr) return;
            const char* safe_msg = msg ? msg : "";
            NSWindow* win = (__bridge NSWindow*)win_ptr;
            NSTextField* label = [[NSTextField alloc] initWithFrame:NSMakeRect(x, y, w, h)];
            [label setStringValue:[NSString stringWithUTF8String:safe_msg]];
            [label setBezeled:NO];
            [label setDrawsBackground:NO];
            [label setEditable:NO];
            [label setSelectable:NO];
            [label setFont:[NSFont systemFontOfSize:18 weight:NSFontWeightMedium]];
            [[win contentView] addSubview:label];
        }
    }

    void evon_win_ejecutar(void* win_ptr) {
        fprintf(stderr, "[C++] 4. Entrando a evon_win_ejecutar (win=%p)\n", win_ptr);
        @autoreleasepool {
            if (!win_ptr) return;
            NSWindow* win = (__bridge NSWindow*)win_ptr;
            [win makeKeyAndOrderFront:nil];
            [NSApp activateIgnoringOtherApps:YES];
            [NSApp run];
        }
    }
}
