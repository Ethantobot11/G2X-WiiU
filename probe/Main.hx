import sdl.SDL;
import sdl.SDLUtil;
import sdl.SDL_Renderer;
import sys.FileSystem;
import sys.io.File;

/**
   G2X Wii U bring-up probes.

   Each probe exits immediately when it succeeds, so the Wii U menu comes
   back. If the console stays on the boot image, that probe hung:

     -D probe1 : hxcpp runtime only (no SDL)
     -D probe2 : SDL_Init
     -D probe3 : SDL_Init + window
     -D probe4 : SDL_Init + window + renderer + one frame
     (nothing) : full color probe (WHITE/RED/GREEN or YELLOW loop)
**/
@:headerInclude("sdl/SDLUtil.h")
class Main {
	static function present(renderer:cpp.Pointer<SDL_Renderer>, color:Int, ms:Int):Void {
		SDL.setRenderDrawColor(renderer, (color >> 16) & 0xFF, (color >> 8) & 0xFF, color & 0xFF, 0xFF);
		SDL.renderClear(renderer);
		SDL.renderPresent(renderer);
		SDL.delay(ms);
	}

	static function main():Void {
		#if probe1
		return;
		#elseif probe2
		SDL.init(SDL.INIT_VIDEO | SDL.INIT_TIMER);
		return;
		#elseif probe3
		if (SDL.init(SDL.INIT_VIDEO | SDL.INIT_TIMER) != 0) return;
		SDL.createWindow("probe3", SDL.WINDOWPOS_CENTERED, SDL.WINDOWPOS_CENTERED, 1280, 720, SDL.WINDOW_SHOWN);
		return;
		#elseif probe4
		if (SDL.init(SDL.INIT_VIDEO | SDL.INIT_TIMER) != 0) return;
		final window = SDL.createWindow("probe4", SDL.WINDOWPOS_CENTERED, SDL.WINDOWPOS_CENTERED, 1280, 720, SDL.WINDOW_SHOWN);
		if (window == null) return;
		var renderer = SDL.createRenderer(window, -1, SDL.RENDERER_ACCELERATED | SDL.RENDERER_PRESENTVSYNC);
		if (renderer == null) renderer = SDL.createRenderer(window, -1, 0);
		if (renderer == null) return;
		present(renderer, 0xFFFFFF, 1000);
		return;
		#else
		if (SDL.init(SDL.INIT_VIDEO | SDL.INIT_TIMER) != 0) return;

		final window = SDL.createWindow("G2X probe", SDL.WINDOWPOS_CENTERED, SDL.WINDOWPOS_CENTERED, 1280, 720, SDL.WINDOW_SHOWN);
		if (window == null) return;

		var renderer = SDL.createRenderer(window, -1, SDL.RENDERER_ACCELERATED | SDL.RENDERER_PRESENTVSYNC);
		if (renderer == null) renderer = SDL.createRenderer(window, -1, 0);
		if (renderer == null) return;

		present(renderer, 0xFFFFFF, 700);
		present(renderer, 0xFF0000, 700);

		var writeOk = false;
		try {
			final base = "fs:/vol/external01/DELTASHIT";
			final dir = base + "/Logs";
			if (!FileSystem.exists(base)) FileSystem.createDirectory(base);
			if (!FileSystem.exists(dir)) FileSystem.createDirectory(dir);
			File.saveContent(dir + "/probe.txt", "probe ok");
			writeOk = true;
		} catch (e:Dynamic) {
			writeOk = false;
		}

		present(renderer, writeOk ? 0x00FF00 : 0xFFFF00, 1500);

		var t = 0;
		while (true) {
			if (SDLUtil.pollQuit()) break;
			present(renderer, (((t * 37) & 0xFF) << 16) | (((t * 91) & 0xFF) << 8) | ((t * 13) & 0xFF), 16);
			t++;
		}
		#end
	}
}
