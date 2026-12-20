import sdl.SDL;
import sdl.SDLUtil;
import cpp.Pointer;
import sdl.SDL_Renderer;
import sys.FileSystem;
import sys.io.File;

/**
   G2X Wii U probe - reports progress with colors, no log file needed:

     WHITE  -> SDL window + renderer created, first frame presented
     RED    -> about to test the SD card
     GREEN  -> SD card write worked (DELTASHIT/Logs/probe.txt)
     YELLOW -> SD card write FAILED
     RAINBOW loop -> the app is running

   If the screen never leaves the boot image, the RPX never started.
   If it stays RED, the SD card access hangs.
**/
@:headerInclude("sdl/SDLUtil.h")
class Main {
	static function present(renderer:Pointer<SDL_Renderer>, color:Int, ms:Int):Void {
		SDL.setRenderDrawColor(renderer, (color >> 16) & 0xFF, (color >> 8) & 0xFF, color & 0xFF, 0xFF);
		SDL.renderClear(renderer);
		SDL.renderPresent(renderer);
		SDL.delay(ms);
	}

	static function main():Void {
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
	}
}
