#!/usr/bin/env python3
"""Send a fake pointer click (XTEST) to an X display, optionally after
holding still so the client receives a press/release pair.

Usage: xclick.py X Y [--display :99] [--hold 0.05]
"""
import sys
import time

from Xlib import X, XK, display
from Xlib.ext import xtest


def main(argv):
    if len(argv) < 3:
        print(__doc__)
        return 2
    x, y = int(argv[1]), int(argv[2])
    dpy_name = ":99"
    hold = 0.05
    rest = argv[3:]
    for i, a in enumerate(rest):
        if a == "--display":
            dpy_name = rest[i + 1]
        elif a == "--hold":
            hold = float(rest[i + 1])

    d = display.Display(dpy_name)
    root = d.screen().root
    xtest.fake_input(d, X.MotionNotify, x=x, y=y)
    d.sync()
    time.sleep(0.05)
    xtest.fake_input(d, X.ButtonPress, 1)
    d.sync()
    time.sleep(hold)
    xtest.fake_input(d, X.ButtonRelease, 1)
    d.sync()
    d.sync()
    # keep the connection open long enough for the event to be delivered
    time.sleep(0.15)
    d.close()
    print("clicked %d,%d on %s" % (x, y, dpy_name))
    return 0


def warp(argv):
    """Move the pointer without clicking.

    Xvfb has no window manager, so the greeter window only gets X input focus
    (and therefore a QML activeFocusItem) once the pointer is over it.
    """
    x, y = int(argv[1]), int(argv[2])
    dpy_name = ":99"
    for i, a in enumerate(argv[3:]):
        if a == "--display":
            dpy_name = argv[4 + i]
    d = display.Display(dpy_name)
    xtest.fake_input(d, X.MotionNotify, x=x, y=y)
    d.sync()
    time.sleep(0.2)
    d.close()
    print("pointer at %d,%d on %s" % (x, y, dpy_name))
    return 0


def types(argv):
    """Type a string by sending XTEST key events (US layout, a-z/0-9 only).

    Usage: xclick.py type abc [--display :99]
    """
    text = argv[1]
    dpy_name = ":99"
    for i, a in enumerate(argv[2:]):
        if a == "--display":
            dpy_name = argv[3 + i]
    d = display.Display(dpy_name)
    for ch in text:
        keysym = XK.string_to_keysym(ch if ch.isalnum() else "space")
        keycode = d.keysym_to_keycode(keysym)
        xtest.fake_input(d, X.KeyPress, keycode)
        d.sync()
        time.sleep(0.03)
        xtest.fake_input(d, X.KeyRelease, keycode)
        d.sync()
        time.sleep(0.05)
    time.sleep(0.2)
    d.close()
    print("typed %r on %s" % (text, dpy_name))
    return 0


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "warp":
        sys.exit(warp(sys.argv[1:]))
    if len(sys.argv) > 1 and sys.argv[1] == "type":
        sys.exit(types(sys.argv[1:]))
    sys.exit(main(sys.argv))
