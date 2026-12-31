#include <X11/Xlib.h>
#include <X11/Xutil.h>
#include <X11/extensions/XInput2.h>
#include <X11/extensions/Xfixes.h>
#include <errno.h>
#include <poll.h>
#include <signal.h>
#include <stdbool.h>
#include <stdio.h>
#include <strings.h>

static volatile sig_atomic_t running = 1;

static void stop(int sig) {
    (void)sig;
    running = 0;
}

static int ignore_x_error(Display *dpy, XErrorEvent *event) {
    (void)dpy;
    (void)event;
    return 0;
}

static bool is_studio_window(Display *dpy, Window window) {
    const Window root = DefaultRootWindow(dpy);

    for (int depth = 0; depth < 32 && window != None && window != root; depth++) {
        XClassHint hint = {0};
        if (XGetClassHint(dpy, window, &hint)) {
            const bool match =
                (hint.res_class && strcasecmp(hint.res_class, "robloxstudiobeta.exe") == 0) ||
                (hint.res_name && strcasecmp(hint.res_name, "robloxstudiobeta.exe") == 0);
            if (hint.res_class) XFree(hint.res_class);
            if (hint.res_name) XFree(hint.res_name);
            if (match) return true;
        }

        Window query_root = None, parent = None, *children = NULL;
        unsigned int count = 0;
        if (!XQueryTree(dpy, window, &query_root, &parent, &children, &count)) break;
        if (children) XFree(children);
        window = parent;
    }
    return false;
}

static bool studio_has_pointer_or_focus(Display *dpy, Window root) {
    Window query_root = None, child = None;
    int root_x, root_y, win_x, win_y;
    unsigned int mask = 0;
    if (XQueryPointer(dpy, root, &query_root, &child, &root_x, &root_y, &win_x, &win_y, &mask) &&
        is_studio_window(dpy, child))
        return true;

    Window focus = None;
    int revert = 0;
    XGetInputFocus(dpy, &focus, &revert);
    return is_studio_window(dpy, focus);
}

static bool right_button_down(Display *dpy, Window root) {
    Window query_root = None, child = None;
    int root_x, root_y, win_x, win_y;
    unsigned int mask = 0;
    return XQueryPointer(dpy, root, &query_root, &child, &root_x, &root_y, &win_x, &win_y, &mask) &&
           (mask & Button3Mask) != 0;
}

int main(void) {
    signal(SIGINT, stop);
    signal(SIGTERM, stop);
    XSetErrorHandler(ignore_x_error);

    Display *dpy = XOpenDisplay(NULL);
    if (!dpy) {
        fprintf(stderr, "roblox-rmb-cursor-fix: cannot open X display\n");
        return 1;
    }

    int opcode, event_base, error_base, major = 2, minor = 0;
    if (!XQueryExtension(dpy, "XInputExtension", &opcode, &event_base, &error_base) ||
        XIQueryVersion(dpy, &major, &minor) != Success ||
        !XFixesQueryExtension(dpy, &event_base, &error_base)) {
        fprintf(stderr, "roblox-rmb-cursor-fix: XInput2 or XFixes unavailable\n");
        XCloseDisplay(dpy);
        return 1;
    }

    Window root = DefaultRootWindow(dpy);
    unsigned char bits[XIMaskLen(XI_LASTEVENT)] = {0};
    XIEventMask mask = {
        .deviceid = XIAllMasterDevices,
        .mask_len = sizeof(bits),
        .mask = bits,
    };
    XISetMask(bits, XI_RawButtonPress);
    XISetMask(bits, XI_RawButtonRelease);
    if (XISelectEvents(dpy, root, &mask, 1) != Success) {
        fprintf(stderr, "roblox-rmb-cursor-fix: cannot observe pointer buttons\n");
        XCloseDisplay(dpy);
        return 1;
    }
    XFlush(dpy);

    bool hidden = false;
    const int xfd = ConnectionNumber(dpy);
    while (running) {
        struct pollfd fd = {.fd = xfd, .events = POLLIN};
        int ready = poll(&fd, 1, hidden ? 100 : -1);
        if (ready < 0) {
            if (errno == EINTR) continue;
            break;
        }

        while (XPending(dpy)) {
            XEvent event;
            XNextEvent(dpy, &event);
            if (event.xcookie.type != GenericEvent || event.xcookie.extension != opcode ||
                !XGetEventData(dpy, &event.xcookie))
                continue;

            XIRawEvent *raw = (XIRawEvent *)event.xcookie.data;
            if (raw->detail == 3 && event.xcookie.evtype == XI_RawButtonPress && !hidden &&
                studio_has_pointer_or_focus(dpy, root)) {
                XFixesHideCursor(dpy, root);
                XFlush(dpy);
                hidden = true;
            } else if (raw->detail == 3 && event.xcookie.evtype == XI_RawButtonRelease && hidden) {
                XFixesShowCursor(dpy, root);
                XFlush(dpy);
                hidden = false;
            }
            XFreeEventData(dpy, &event.xcookie);
        }

        if (hidden && (!right_button_down(dpy, root) || !studio_has_pointer_or_focus(dpy, root))) {
            XFixesShowCursor(dpy, root);
            XFlush(dpy);
            hidden = false;
        }
    }

    if (hidden) {
        XFixesShowCursor(dpy, root);
        XFlush(dpy);
    }
    XCloseDisplay(dpy);
    return 0;
}
