#import <Metal/Metal.h>

#include "../shaders.h"
#include "../textures.h"
#include "drawscreen.h"

extern struct gui_screen screen;

static const gvec(_Float16,2) bgverts[] = {
	{1.0f16, -1.0f16},
	{-1.0f16, -1.0f16},
	{1.0f16, 1.0f16},
	{-1.0f16, 1.0f16}
};

static void drawsubscreen_init(struct gui_drawscreen *, id device, struct shaders *, enum gui_screen_type);

static void draw_background(id<MTLRenderCommandEncoder>,
		id<MTLRenderPipelineState>);

struct gui_drawscreen *gui_drawscreen_init(struct gui_drawscreen *drawscreen, id
		device, struct shaders *shdr) {
	enum gui_screen_type type = screen.type;
	drawscreen->shdr_background = shdr->background;
	drawscreen->type = type;
	drawsubscreen_init(drawscreen, device, shdr, type);

	return drawscreen;
}

void gui_drawscreen_release(struct gui_drawscreen *drawscreen) {
	switch(drawscreen->type) {
		case GUI_SCREEN_MAINMENU:
			gui_drawmainmenu_release(&drawscreen->screens.mainmenu);
			break;
		case GUI_SCREEN_HOSTWORLD:
			gui_drawhostworld_release(
					&drawscreen->screens.hostworld);
			break;
		case GUI_SCREEN_LOADING:
			gui_drawloading_release(&drawscreen->screens.loading);
			break;
		default:
			break;
	}
}

void gui_drawscreen_switch(struct gui_drawscreen *drawscreen, id device,
		struct shaders *shdr) {
	enum gui_screen_type type = screen.type;
	if (__builtin_expect(type == drawscreen->type, 1))
		return;

	gui_drawscreen_release(drawscreen);

	drawscreen->type = type;
	drawsubscreen_init(drawscreen, device, shdr, type);
}

void gui_drawscreen_draw_opaque(struct gui_drawscreen *screen, id
		render_encoder) {
	switch(screen->type) {
		case GUI_SCREEN_MAINMENU:
			gui_drawmainmenu_draw_opaque(&screen->screens.mainmenu,
					render_encoder);
			draw_background(render_encoder,
					screen->shdr_background);
			break;
		case GUI_SCREEN_HOSTWORLD:
			gui_drawhostworld_draw_opaque(
					&screen->screens.hostworld,
					render_encoder);
			draw_background(render_encoder,
					screen->shdr_background);
			break;
		case GUI_SCREEN_LOADING:
			draw_background(render_encoder,
					screen->shdr_background);
		default:
			break;
	}
}

void gui_drawscreen_draw_blended(struct gui_drawscreen *screen, id
		render_encoder) {
	switch(screen->type) {
		case GUI_SCREEN_MAINMENU:
			gui_drawmainmenu_draw_blended(&screen->screens.mainmenu,
					render_encoder);
			break;
		case GUI_SCREEN_HOSTWORLD:
			gui_drawhostworld_draw_blended(
					&screen->screens.hostworld,
					render_encoder);
			break;
		case GUI_SCREEN_LOADING:
			gui_drawloading_draw_blended(&screen->screens.loading,
					render_encoder);
			break;
		default:
			break;
	}
}

static void drawsubscreen_init(struct gui_drawscreen *drawscreen, id device,
		struct shaders *shdr, enum gui_screen_type type) {
	switch(type) {
		case GUI_SCREEN_MAINMENU:
			drawscreen->screens.mainmenu.pipeline.button =
				shdr->button;
			drawscreen->screens.mainmenu.pipeline.text = shdr->text;
			drawscreen->screens.mainmenu.texture.font =
				tex.font.font;
			drawscreen->screens.mainmenu.texture.gui = tex.gui.gui;

			gui_drawmainmenu_init(&drawscreen->screens.mainmenu,
					&screen.screens.mainmenu, device);
			break;
		case GUI_SCREEN_HOSTWORLD:
			drawscreen->screens.hostworld.pipeline.button =
				shdr->button;
			drawscreen->screens.hostworld.pipeline.text =
				shdr->text;
			drawscreen->screens.hostworld.texture.font =
				tex.font.font;
			drawscreen->screens.hostworld.texture.gui =
				tex.gui.gui;

			gui_drawhostworld_init(&drawscreen->screens.hostworld,
					&screen.screens.hostworld, device);
			break;
		case GUI_SCREEN_LOADING:
			drawscreen->screens.loading.pipeline_text = shdr->text;
			drawscreen->screens.loading.texture_font =
				tex.font.font;

			gui_drawloading_init(&drawscreen->screens.loading,
					device);
			break;
		default:
			break;
	}
}

static void draw_background(id<MTLRenderCommandEncoder> enc,
		id<MTLRenderPipelineState> background) {
	[enc setRenderPipelineState:background];

	[enc setVertexBytes:bgverts length:sizeof(bgverts)
		    atIndex:16];

	[enc setFragmentTexture:tex.gui.background atIndex:0];

	[enc drawPrimitives:MTLPrimitiveTypeTriangleStrip
		vertexStart:0
		vertexCount:4];

}
