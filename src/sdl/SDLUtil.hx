package sdl;

import cpp.Pointer;
import cpp.RawPointer;
import cpp.UInt8;

/**
   Thin helpers around the SDL calls that take C structs by value or pointer.
   The structs are created on the C++ side, so Haxe code never needs to map them.
**/
@:headerInclude("SDL2/SDL.h")
@:headerCode('
static inline void g2x_sdl_fill_rect(SDL_Renderer *r, int x, int y, int w, int h)
{
	SDL_Rect rc = { x, y, w, h };
	SDL_RenderFillRect(r, &rc);
}

static inline void g2x_sdl_draw_rect(SDL_Renderer *r, int x, int y, int w, int h)
{
	SDL_Rect rc = { x, y, w, h };
	SDL_RenderDrawRect(r, &rc);
}

static inline void g2x_sdl_draw_line(SDL_Renderer *r, int x1, int y1, int x2, int y2)
{
	SDL_RenderDrawLine(r, x1, y1, x2, y2);
}

static inline void g2x_sdl_copy(SDL_Renderer *r, SDL_Texture *t, int x, int y, int w, int h)
{
	SDL_Rect dst = { x, y, w, h };
	SDL_RenderCopy(r, t, NULL, &dst);
}

static inline void g2x_sdl_copy_ex(SDL_Renderer *r, SDL_Texture *t,
	int sx, int sy, int sw, int sh,
	int dx, int dy, int dw, int dh,
	double angle, int flip)
{
	SDL_Rect src = { sx, sy, sw, sh };
	SDL_Rect dst = { dx, dy, dw, dh };
	SDL_RenderCopyEx(r, t, &src, &dst, angle, NULL, (SDL_RendererFlip)flip);
}

static inline int g2x_sdl_update_texture(SDL_Texture *t, unsigned char *pixels, int pitch)
{
	return SDL_UpdateTexture(t, NULL, pixels, pitch);
}

static inline SDL_Surface *g2x_sdl_load_bmp(const char *path)
{
	return SDL_LoadBMP(path);
}

static inline int g2x_sdl_poll_quit()
{
	SDL_Event e;
	while (SDL_PollEvent(&e))
	{
		if (e.type == SDL_QUIT)
			return 1;
	}
	return 0;
}

static int g2x_sdl_tex_w = 0;
static int g2x_sdl_tex_h = 0;

static inline void g2x_sdl_query_texture(SDL_Texture *t)
{
	SDL_QueryTexture(t, NULL, NULL, &g2x_sdl_tex_w, &g2x_sdl_tex_h);
}

static inline int g2x_sdl_texture_w() { return g2x_sdl_tex_w; }
static inline int g2x_sdl_texture_h() { return g2x_sdl_tex_h; }
')
class SDLUtil {
	public static inline function fillRect(r:Pointer<SDL_Renderer>, x:Int, y:Int, w:Int, h:Int):Void
		untyped __cpp__('g2x_sdl_fill_rect({0},{1},{2},{3},{4})', r, x, y, w, h);

	public static inline function drawRect(r:Pointer<SDL_Renderer>, x:Int, y:Int, w:Int, h:Int):Void
		untyped __cpp__('g2x_sdl_draw_rect({0},{1},{2},{3},{4})', r, x, y, w, h);

	public static inline function drawLine(r:Pointer<SDL_Renderer>, x1:Int, y1:Int, x2:Int, y2:Int):Void
		untyped __cpp__('g2x_sdl_draw_line({0},{1},{2},{3},{4})', r, x1, y1, x2, y2);

	public static inline function copy(r:Pointer<SDL_Renderer>, t:Pointer<SDL_Texture>, x:Int, y:Int, w:Int, h:Int):Void
		untyped __cpp__('g2x_sdl_copy({0},{1},{2},{3},{4},{5})', r, t, x, y, w, h);

	public static inline function copyEx(r:Pointer<SDL_Renderer>, t:Pointer<SDL_Texture>,
		sx:Int, sy:Int, sw:Int, sh:Int, dx:Int, dy:Int, dw:Int, dh:Int, angle:Float, flip:Int):Void
		untyped __cpp__('g2x_sdl_copy_ex({0},{1},{2},{3},{4},{5},{6},{7},{8},{9},{10},{11})',
			r, t, sx, sy, sw, sh, dx, dy, dw, dh, angle, flip);

	public static inline function updateTexture(t:Pointer<SDL_Texture>, pixels:Array<UInt8>, pitch:Int):Int
		return untyped __cpp__('g2x_sdl_update_texture({0},(unsigned char *){1}.mPtr->getBase(),{2})', t, pixels, pitch);

	public static inline function loadBmp(path:String):Pointer<SDL_Surface>
		return untyped __cpp__('g2x_sdl_load_bmp({0})', path);

	/** Polls SDL events; returns true when the app should quit. */
	public static inline function pollQuit():Bool
		return untyped __cpp__('g2x_sdl_poll_quit()') != 0;

	public static inline function queryTexture(t:Pointer<SDL_Texture>):Void
		untyped __cpp__('g2x_sdl_query_texture({0})', t);

	public static inline function textureWidth():Int
		return untyped __cpp__('g2x_sdl_texture_w()');

	public static inline function textureHeight():Int
		return untyped __cpp__('g2x_sdl_texture_h()');
}
