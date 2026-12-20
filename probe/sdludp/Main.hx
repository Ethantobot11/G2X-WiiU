import cpp.Pointer;
import sdl.SDL;
import sdl.SDL_Renderer;

/**
   G2X Wii U SDL probe with UDP logging - isolates SDL from G2X.

   Run tools/udp-log.ps1 on the PC, then launch. Every line is broadcast on
   UDP 4405 before the call it describes, so the last line received is the
   call that hangs:

     sdl: SDL_Init begin / ok
     sdl: CreateWindow ok
     sdl: CreateRenderer ok
     sdl: first present ok
     sdl: loop done / SDL_Quit ok

   If it stops at "SDL_Init begin", SDL's own init (GX2/ProcUI) is blocking.
   If it gets past "first present ok", SDL works and the problem is in G2X.
**/
@:headerCode('
#include <whb/log.h>
static inline void g2x_probe_log(const char *msg) { WHBLogPrint(msg); }
')
class Main {
	static inline function log(msg:String):Void
		untyped __cpp__('g2x_probe_log({0}.utf8_str())', msg);

	static function main():Void {
		log("sdl: SDL_Init begin");
		if (SDL.init(SDL.INIT_VIDEO | SDL.INIT_TIMER | SDL.INIT_EVENTS) != 0) {
			log("sdl: SDL_Init failed");
			return;
		}
		log("sdl: SDL_Init ok");

		final window = SDL.createWindow("G2X SDL probe", SDL.WINDOWPOS_CENTERED, SDL.WINDOWPOS_CENTERED, 1280, 720, SDL.WINDOW_SHOWN);
		if (window == null) {
			log("sdl: CreateWindow failed");
			return;
		}
		log("sdl: CreateWindow ok");

		var renderer:Pointer<SDL_Renderer> = SDL.createRenderer(window, -1, SDL.RENDERER_ACCELERATED | SDL.RENDERER_PRESENTVSYNC);
		if (renderer == null) renderer = SDL.createRenderer(window, -1, 0);
		if (renderer == null) {
			log("sdl: CreateRenderer failed");
			return;
		}
		log("sdl: CreateRenderer ok");

		SDL.setRenderDrawColor(renderer, 255, 255, 255, 255);
		SDL.renderClear(renderer);
		SDL.renderPresent(renderer);
		log("sdl: first present ok");

		for (i in 0...180) {
			SDL.setRenderDrawColor(renderer, (i * 7) & 0xFF, (i * 3) & 0xFF, (i * 11) & 0xFF, 255);
			SDL.renderClear(renderer);
			SDL.renderPresent(renderer);
			SDL.delay(16);
		}
		log("sdl: loop done");

		SDL.quit();
		log("sdl: SDL_Quit ok");
	}
}
