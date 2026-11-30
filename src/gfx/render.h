/*************************************************
 *File----------src/gfx/render.h
 *Project-------Compute-Shaders
 *Author--------Justin Kachele
 *Created-------Wednesday Nov 11, 2026 14:15:08 EST
 *License-------GNU GPL-3.0
 ************************************************/
#ifndef RENDER_H
#define RENDER_H

#include "../util.h"
#include "camera.h"
#include "font.h"
#include "../items/item.h"

struct renderer {
        struct camera camera;
        int numItems;
        struct item *items;
        struct font font;

        float dt;
        float fps;
        float avgFps;
};

struct renderer render_init(float winWidth, float winHeight);
void render_update(struct renderer *self, float dt);
void render(struct renderer self);

#endif

