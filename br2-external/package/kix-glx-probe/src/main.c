/*
 * KIX Alpha OS OpenGL/GLX software-renderer probe.
 * MIT License; see LICENSE in this directory.
 */

#include <stdio.h>
#include <stdlib.h>

#include <X11/Xlib.h>
#include <X11/Xutil.h>
#include <GL/gl.h>
#include <GL/glx.h>

int main(void)
{
    Display *display = XOpenDisplay(NULL);
    if (display == NULL) {
        fputs("KIX_GLX_ERROR=Cannot connect to the X server\n", stderr);
        return 2;
    }

    int attributes[] = {
        GLX_RGBA,
        GLX_DOUBLEBUFFER,
        GLX_RED_SIZE, 8,
        GLX_GREEN_SIZE, 8,
        GLX_BLUE_SIZE, 8,
        None
    };

    XVisualInfo *visual = glXChooseVisual(
        display,
        DefaultScreen(display),
        attributes
    );
    if (visual == NULL) {
        fputs("KIX_GLX_ERROR=No compatible GLX visual\n", stderr);
        XCloseDisplay(display);
        return 3;
    }

    Colormap colormap = XCreateColormap(
        display,
        RootWindow(display, visual->screen),
        visual->visual,
        AllocNone
    );

    XSetWindowAttributes window_attributes;
    window_attributes.colormap = colormap;
    window_attributes.event_mask = StructureNotifyMask | ExposureMask;

    Window window = XCreateWindow(
        display,
        RootWindow(display, visual->screen),
        0, 0, 320, 200,
        0,
        visual->depth,
        InputOutput,
        visual->visual,
        CWColormap | CWEventMask,
        &window_attributes
    );

    XMapWindow(display, window);
    XSync(display, False);

    GLXContext context = glXCreateContext(display, visual, NULL, True);
    if (context == NULL) {
        fputs("KIX_GLX_ERROR=Could not create a GLX context\n", stderr);
        XDestroyWindow(display, window);
        XFreeColormap(display, colormap);
        XFree(visual);
        XCloseDisplay(display);
        return 4;
    }

    if (!glXMakeCurrent(display, window, context)) {
        fputs("KIX_GLX_ERROR=Could not activate the GLX context\n", stderr);
        glXDestroyContext(display, context);
        XDestroyWindow(display, window);
        XFreeColormap(display, colormap);
        XFree(visual);
        XCloseDisplay(display);
        return 5;
    }

    const GLubyte *vendor = glGetString(GL_VENDOR);
    const GLubyte *renderer = glGetString(GL_RENDERER);
    const GLubyte *version = glGetString(GL_VERSION);

    printf("KIX_GLX_VENDOR=%s\n", vendor ? (const char *)vendor : "unknown");
    printf("KIX_GLX_RENDERER=%s\n", renderer ? (const char *)renderer : "unknown");
    printf("KIX_GLX_VERSION=%s\n", version ? (const char *)version : "unknown");

    glFinish();
    glXMakeCurrent(display, None, NULL);
    glXDestroyContext(display, context);
    XDestroyWindow(display, window);
    XFreeColormap(display, colormap);
    XFree(visual);
    XCloseDisplay(display);

    if (renderer == NULL) {
        return 6;
    }

    return 0;
}
