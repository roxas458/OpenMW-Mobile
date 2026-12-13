// EGL does not work reliably for feature detection.
// Instead, we initialize gl4es manually.
#ifdef OPENMW_GL4ES_MANUAL_INIT
#include "gl4esinit.h"

// For glHint
#include <GL/gl.h>
#include <SDL_stdinc.h>

extern "C"
{

#include <gl4es/gl4eshint.h>
#include <gl4es/gl4esinit.h>

    static SDL_Window* gWindow;

    void openmw_gl4es_GetMainFBSize(int* width, int* height)
    {
#ifdef OPENMW_MOBILE_IOS
        SDL_GL_GetDrawableSize(gWindow, width, height);
#else
        SDL_GetWindowSize(gWindow, width, height);
#endif
    }

    void openmw_gl4es_init(SDL_Window* window)
    {
        gWindow = window;
        set_getprocaddress(SDL_GL_GetProcAddress);
        set_getmainfbsize(openmw_gl4es_GetMainFBSize);
#ifdef OPENMW_MOBILE_IOS
        SDL_setenv("LIBGL_ES", "2", 1);
#endif
        initialize_gl4es();

        // merge glBegin/glEnd in beams and console
        glHint(GL_BEGINEND_HINT_GL4ES, 1);
        // dxt unpacked to 16-bit looks ugly
        glHint(GL_AVOID16BITS_HINT_GL4ES, 1);
    }

} // extern "C"

#endif // OPENMW_GL4ES_MANUAL_INIT
