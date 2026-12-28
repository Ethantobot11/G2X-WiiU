package g2x;

import cpp.Pointer;
import cpp.UInt8;
import sdl.SDL;
import sdl.SDL_image;
import sdl.SDLUtil;
import sdl.SDL_Renderer;
import sdl.SDL_Texture;
import sdl.SDL_Window;
import g2x.font.Font8x8;

using StringTools;

/**
   G2 is the core of G2X.

   It owns the SDL renderers (TV and GamePad - the Wii U video backend is
   GX2 based), the 8x8 built-in font texture and the global game state.
**/
@:headerInclude("sdl/SDLUtil.h")
@:headerCode('
#ifdef __WIIU__
#include <whb/log.h>
static inline void g2x_whb_log(const char *msg) { WHBLogPrint(msg); }
#else
static inline void g2x_whb_log(const char *msg) { }
#endif
')
class G2 {
	public static inline var TV_WIDTH:Int = 1280;
	public static inline var TV_HEIGHT:Int = 720;
	public static inline var DRC_WIDTH:Int = 854;
	public static inline var DRC_HEIGHT:Int = 480;

	/**
	   citro-compatible screen size aliases. These follow the logical size
	   passed to `init` (both screens share it), not the physical resolution.
	**/
	public static var WIDTH:Int = TV_WIDTH;
	public static var HEIGHT:Int = TV_HEIGHT;
	public static var BOTTOM_WIDTH:Int = DRC_WIDTH;
	public static var BOTTOM_HEIGHT:Int = DRC_HEIGHT;

	/** Logical screen size (TV). */
	public static var width(default, null):Int = TV_WIDTH;
	public static var height(default, null):Int = TV_HEIGHT;

	@:noCompletion public static var renderer(default, null):Pointer<SDL_Renderer>;
	@:noCompletion public static var drcRenderer(default, null):Pointer<SDL_Renderer>;
	static var window:Pointer<SDL_Window>;
	static var drcWindow:Pointer<SDL_Window>;
	static var initialized:Bool = false;

	/**
	   Draw target used by the draw calls: true = GamePad, false = TV.
	   Set by G2Object subclasses before drawing.
	**/
	public static var bottom:Bool = false;

	/**
	   Overrides the draw target for every call: -1 = use each object's own
	   screen, 0 = force TV, 1 = force GamePad. G2Game uses this to mirror the
	   frame onto both screens.
	**/
	public static var forceBottom:Int = -1;

	/** True during the mirrored second draw pass (input effects suppressed). */
	public static var mirrorPass:Bool = false;

	/** Whether the GamePad renderer exists. */
	public static inline function hasDrc():Bool
		return drcRenderer != null;

/** Whether to mirror the TV frame onto the GamePad. Set false to disable GamePad rendering entirely. */
	public static var drcEnabled:Bool = true;

/** Render the GamePad only every N+1 frames (0 = every frame, 1 = every 2nd, 2 = every 3rd, ...). Helps when the GamePad vsync bottlenecks the TV frame rate. */
	public static var drcSkipFrames:Int = 0;

public static var drcFrameCounter:Int = 0;

	/** Effective draw target as a bool (true = GamePad). */
	public static inline function onBottom():Bool
		return forceBottom >= 0 ? forceBottom == 1 : (bottom && drcRenderer != null);

	public static inline function activeRenderer():Pointer<SDL_Renderer>
		return onBottom() ? drcRenderer : renderer;

	static inline function targetIndex():Int
		return onBottom() ? 1 : 0;

	// Helper textures exist once per renderer (TV and GamePad).
	static var whiteTextureTV:Pointer<SDL_Texture>;
	static var whiteTextureDRC:Pointer<SDL_Texture>;
	static var fontTextureTV:Pointer<SDL_Texture>;
	static var fontTextureDRC:Pointer<SDL_Texture>;

	/** Color used to clear the screen each frame. */
	public static var clearColor:G2Color = 0xFF101018;

	/** Requested frames per second (0 = unlimited). */
	public static var targetFps:Int = 60;

	/** Time since the last frame, in milliseconds. */
	public static var deltaTime:Int = 16;

	/** Total elapsed time in seconds. */
	public static var elapsedTime:Float = 0;

	/** Frames rendered since startup. */
	public static var frameCount:Int = 0;

	/** Smoothed FPS measurement. */
	public static var measuredFps:Float = 0;

	// ---- Camera ----
	public static var cameraX:Float = 0;
	public static var cameraY:Float = 0;
	public static var cameraZoom:Float = 1;

	// ---- Global state ----
	public static var state:G2State;
	public static var substate:G2SubState;
	public static var globalOverlay:G2Object;
	public static var globalOverlay2:G2Object;
	public static var random:G2Random = new G2Random();
	public static var caches:G2Cache = new G2Cache();
	public static var save:G2Save = new G2Save();
	public static var sound:G2SoundSystem = new G2SoundSystem();

	// =====================================================================
	//  Setup
	// =====================================================================

	/** Starts SDL, creates the TV and GamePad renderers and the font textures. */
	public static function init(?title:String = "G2X", ?w:Int, ?h:Int):Bool {
		if (initialized) return true;

		width = w == null ? TV_WIDTH : w;
		height = h == null ? TV_HEIGHT : h;
		// Both screens draw in the same logical space.
		WIDTH = width;
		HEIGHT = height;
		BOTTOM_WIDTH = width;
		BOTTOM_HEIGHT = height;

		bootLog("G2.init: SDL_Init");
		if (SDL.init(SDL.INIT_VIDEO | SDL.INIT_TIMER | SDL.INIT_EVENTS) != 0) {
			bootLog("G2: SDL_Init failed: " + lastError());
			return false;
		}

		bootLog("G2.init: SDL_CreateWindow (TV)");
		window = SDL.createWindow(title, SDL.WINDOWPOS_CENTERED, SDL.WINDOWPOS_CENTERED, width, height, SDL.WINDOW_SHOWN);
		if (window == null) {
			bootLog("G2: could not create window: " + lastError());
			return false;
		}

		bootLog("G2.init: SDL_CreateRenderer (TV)");
		renderer = SDL.createRenderer(window, -1, SDL.RENDERER_ACCELERATED | SDL.RENDERER_PRESENTVSYNC);
		if (renderer == null)
			renderer = SDL.createRenderer(window, -1, 0);
		if (renderer == null) {
			bootLog("G2: could not create renderer: " + lastError());
			return false;
		}

		SDL.renderSetLogicalSize(renderer, width, height);
		SDL.setRenderDrawBlendMode(renderer, SDL.BLENDMODE_BLEND);

		// Second window for the GamePad screen.
		bootLog("G2.init: SDL_CreateWindow (GamePad)");
		drcWindow = SDL.createWindow("GamePad", SDL.WINDOWPOS_CENTERED, SDL.WINDOWPOS_CENTERED,
			DRC_WIDTH, DRC_HEIGHT, SDL.WINDOW_WIIU_GAMEPAD_ONLY);
		if (drcWindow != null) {
			drcRenderer = SDL.createRenderer(drcWindow, -1, SDL.RENDERER_ACCELERATED);
// GamePad renderer intentionally NOT vsynced: on real Wii U hardware the
// TV and GamePad can have slightly different refresh timings, and waiting
// for both vsyncs cuts the TV frame rate roughly in half. The TV renderer
// keeps PRESENTVSYNC so the main display stays smooth.
			if (drcRenderer == null)
				drcRenderer = SDL.createRenderer(drcWindow, -1, 0);
			if (drcRenderer != null) {
				// Same logical space as the TV so game coordinates mean the
				// same thing on both screens (the DRC is just scaled up).
				SDL.renderSetLogicalSize(drcRenderer, width, height);
				SDL.setRenderDrawBlendMode(drcRenderer, SDL.BLENDMODE_BLEND);
			}
		}
		if (drcRenderer == null)
			bootLog("G2.init: GamePad renderer unavailable, using TV only");

		SDL.showCursor(0);

		#if sdl_image
		bootLog("G2.init: IMG_Init");
		SDL_image.init(SDL_image.INIT_PNG | SDL_image.INIT_JPG);
		#end

		#if romfs
		bootLog("G2.init: romfsInit");
		wiiu.Storage.romfsInit();
		#end

		bootLog("G2.init: done");

		initialized = true;
		return true;
	}


	/** Changes the logical coordinate size used by the game/input (keeps the physical window). */
	public static function setLogicalSize(w:Int, h:Int):Void {
		width = w;
		height = h;
		WIDTH = w;
		HEIGHT = h;
		BOTTOM_WIDTH = w;
		BOTTOM_HEIGHT = h;
		if (renderer != null) SDL.renderSetLogicalSize(renderer, w, h);
		if (drcRenderer != null) SDL.renderSetLogicalSize(drcRenderer, w, h);
	}

	static function lastError():String
		return untyped __cpp__('::String(SDL_GetError())');

	static function whiteTexture():Pointer<SDL_Texture> {
		final onDrc = targetIndex() == 1;
		if (onDrc ? whiteTextureDRC != null : whiteTextureTV != null)
			return onDrc ? whiteTextureDRC : whiteTextureTV;

		final target = onDrc ? drcRenderer : renderer;
		final pixels = haxe.io.Bytes.alloc(4);
		pixels.set(0, 0xFF);
		pixels.set(1, 0xFF);
		pixels.set(2, 0xFF);
		pixels.set(3, 0xFF);
		final texture = SDL.createTexture(target, SDL.PIXELFORMAT_ARGB8888, SDL.TEXTUREACCESS_STATIC, 1, 1);
		if (texture != null) {
			SDLUtil.updateTexture(texture, pixels.getData(), 4);
			SDL.setTextureBlendMode(texture, SDL.BLENDMODE_BLEND);
		}
		if (onDrc) whiteTextureDRC = texture; else whiteTextureTV = texture;
		return texture;
	}

	static function fontTexture():Pointer<SDL_Texture> {
		final onDrc = targetIndex() == 1;
		if (onDrc ? fontTextureDRC != null : fontTextureTV != null)
			return onDrc ? fontTextureDRC : fontTextureTV;
		final texture = buildFontTexture(onDrc ? drcRenderer : renderer);
		if (onDrc) fontTextureDRC = texture; else fontTextureTV = texture;
		return texture;
	}

	static function buildFontTexture(target:Pointer<SDL_Renderer>):Pointer<SDL_Texture> {
		final size = 128;
		final data = Font8x8.DATA;
		final pixels = haxe.io.Bytes.alloc(size * size * 4);
		for (c in 0...256) {
			final cx = (c % 16) * 8;
			final cy = Std.int(c / 16) * 8;
			for (row in 0...8) {
				final bits = data.get(c * 8 + row);
				for (col in 0...8) {
					final on = ((bits >> (7 - col)) & 1) != 0;
					final p = ((cy + row) * size + (cx + col)) * 4;
					pixels.set(p, on ? 0xFF : 0);
					pixels.set(p + 1, on ? 0xFF : 0);
					pixels.set(p + 2, on ? 0xFF : 0);
					pixels.set(p + 3, on ? 0xFF : 0);
				}
			}
		}
		final texture = SDL.createTexture(target, SDL.PIXELFORMAT_ARGB8888, SDL.TEXTUREACCESS_STATIC, size, size);
		if (texture != null) {
			SDLUtil.updateTexture(texture, pixels.getData(), size * 4);
			SDL.setTextureBlendMode(texture, SDL.BLENDMODE_BLEND);
		}
		return texture;
	}

	public static function shutdown():Void {
		if (!initialized) return;
		caches.clear();
		if (whiteTextureTV != null) { SDL.destroyTexture(whiteTextureTV); whiteTextureTV = null; }
		if (whiteTextureDRC != null) { SDL.destroyTexture(whiteTextureDRC); whiteTextureDRC = null; }
		if (fontTextureTV != null) { SDL.destroyTexture(fontTextureTV); fontTextureTV = null; }
		if (fontTextureDRC != null) { SDL.destroyTexture(fontTextureDRC); fontTextureDRC = null; }
		#if sdl_image
		SDL_image.quit();
		#end
		#if romfs
		wiiu.Storage.romfsExit();
		#end
		if (drcRenderer != null) { SDL.destroyRenderer(drcRenderer); drcRenderer = null; }
		if (drcWindow != null) { SDL.destroyWindow(drcWindow); drcWindow = null; }
		if (renderer != null) { SDL.destroyRenderer(renderer); renderer = null; }
		if (window != null) { SDL.destroyWindow(window); window = null; }
		SDL.quit();
		initialized = false;
	}

	// =====================================================================
	//  Boot log & asset paths
	// =====================================================================

	static var bootLogFile:sys.io.FileOutput;

	/** Messages logged since startup, shown by `drawBootScreen`. */
	public static var bootMessages:Array<String> = [];

	/** Show a diagnostic screen during boot. */
	public static var showBootScreen:Bool = true;

	/** Creates a directory (and its parents) if needed. */
	public static function ensureDir(path:String):Bool {
		if (path == null || path == "") return false;
		try {
			if (sys.FileSystem.exists(path)) return true;
			final parent = haxe.io.Path.directory(path);
			if (parent != null && parent != "" && parent != path) ensureDir(parent);
			sys.FileSystem.createDirectory(path);
			return true;
		} catch (e:Dynamic) {
			return false;
		}
	}

	/** Writes to stdout and to DELTASHIT/Logs/G2X_boot.log on the SD card. */
	public static function bootLog(message:String):Void {
		trace(message);
		bootMessages.push(message);
		// Also goes to wut's log handlers - if the app was started with UDP
		// logging, the line is broadcast to 255.255.255.255:4405 as well.
		try untyped __cpp__('g2x_whb_log({0}.utf8_str())', message) catch (e:Dynamic) {}
		try {
			if (bootLogFile == null) {
				final dir = "fs:/vol/external01/DELTASHIT/Logs";
				ensureDir(dir);
				final path = dir + "/G2X_boot.log";
				bootLogFile = sys.FileSystem.exists(path) ?
					sys.io.File.append(path, false) : sys.io.File.write(path, false);
				bootLogFile.writeString("=== G2X boot " + Date.now().toString() + " ===\n");
			}
			bootLogFile.writeString(message + "\n");
			bootLogFile.flush();
		} catch (e:Dynamic) {}
	}

	/** Show the live input state (-D input_debug). */
	public static inline var inputDebug:Bool = #if input_debug true #else false #end;

	/** Draws raw + mapped input values on the TV. */
	public static function drawInputDebug():Void {
		final prev = bottom;
		bottom = false;
		final vpad = wiiu.Input.gamepadHold();
		final vtrig = wiiu.Input.gamepadPressed();
		drawText('vpad ' + StringTools.hex(vpad, 8) + ' trig ' + StringTools.hex(vtrig, 8), 8, 8, 0xFFFFFFFF, 1, 1, 1);
		final raw = wiiu.Input.rawTouchX() + ',' + wiiu.Input.rawTouchY();
		final cal = wiiu.Input.touchPressed() ? wiiu.Input.touchX() + ',' + wiiu.Input.touchY() : '-';
		drawText('raw ' + raw + ' cal ' + cal, 8, 24, 0xFFFFFFFF, 1, 1, 1);
		drawText('g2 ' + StringTools.hex(G2Input.held, 8) + ' press ' + StringTools.hex(G2Input.pressed, 8), 8, 40, 0xFFFFFFFF, 1, 1, 1);
		drawText('g2 touch ' + (G2Input.touched ? G2Input.touchX + ',' + G2Input.touchY : '-'), 8, 56, 0xFFFFFFFF, 1, 1, 1);
		// Crosshair: exactly where the mapped touch lands.
		if (G2Input.touched)
			drawRect(G2Input.touchX - 3, G2Input.touchY - 3, 6, 6, 0xFFFF00FF);
		bottom = prev;
	}

	/** Draws the boot messages on the TV so boot progress is visible on hardware. */
	public static function drawBootScreen(?extra:Array<String>):Void {
		if (renderer == null) return;
		bottom = false;
		beginFrame();
		drawRect(0, 0, width, height, 0xFF101018);
		var y = 30.0;
		drawText("G2X boot", 30, y, 0xFFFFFFFF, 1, 3, 3);
		y += 44;
		for (message in bootMessages) {
			drawText(message, 30, y, 0xFF9AD0FF, 1, 1.5, 1.5);
			y += 18;
		}
		if (extra != null) {
			for (message in extra) {
				drawText(message, 30, y, 0xFFFFD700, 1, 1.5, 1.5);
				y += 18;
			}
		}
		drawText('TV ${width}x${height}  GamePad: ' + (drcRenderer != null ? "yes" : "no"),
			30, height - 40, 0xFF808080, 1, 1.5, 1.5);
		endFrame();
	}

	/** Places where game assets may live, in lookup order. */
	public static var contentRoots:Array<String> = [
		"fs:/vol/content/",
		"romfs:/",
		"fs:/vol/external01/",
		"fs:/vol/external01/DELTASHIT/"
	];

	/**
	   Resolves an asset path against the WUHB content, romfs and the SD card,
	   so games find their files whichever way the app was launched.
	**/
	public static function resolveAsset(path:String):String {
		if (path == null || path == "") return path;
		try {
			if (sys.FileSystem.exists(path)) return path;

			var rest = path;
			for (prefix in ["fs:/vol/content/", "romfs:/", "fs:/vol/external01/"]) {
				if (rest.startsWith(prefix)) {
					rest = rest.substr(prefix.length);
					break;
				}
			}
			if (rest == path) return path;

			for (root in contentRoots) {
				final candidate = root + rest;
				if (sys.FileSystem.exists(candidate)) return candidate;
			}
		} catch (e:Dynamic) {}
		return path;
	}

	// =====================================================================
	//  Frame
	// =====================================================================

	public static function beginFrame():Void {
		bottom = false;
		SDL.setRenderDrawColor(renderer, clearColor.red, clearColor.green, clearColor.blue, clearColor.alpha);
		SDL.renderClear(renderer);
		if (drcRenderer != null) {
			SDL.setRenderDrawColor(drcRenderer, clearColor.red, clearColor.green, clearColor.blue, clearColor.alpha);
			SDL.renderClear(drcRenderer);
		}
	}

	public static function endFrame():Void {
		SDL.renderPresent(renderer);

		// GamePad mirror: only present to the DRC if enabled and not skipped.
		if (drcEnabled && drcRenderer != null) {
			drcFrameCounter++;
			if (drcSkipFrames == 0 || drcFrameCounter % (drcSkipFrames + 1) == 0) {
				SDL.renderPresent(drcRenderer);
			}
		}
		frameCount++;
	}

	// =====================================================================
	//  Camera
	// =====================================================================

	public static inline function screenX(x:Float):Float return (x - cameraX) * cameraZoom;
	public static inline function screenY(y:Float):Float return (y - cameraY) * cameraZoom;

	public static function resetCamera():Void {
		cameraX = 0;
		cameraY = 0;
		cameraZoom = 1;
	}

	// =====================================================================
	//  Drawing
	// =====================================================================

	/** Loads an image (PNG/JPG with -D sdl_image, BMP otherwise) as a texture. */
	public static function loadTexture(path:String, ?forBottom:Bool = false):Pointer<SDL_Texture> {
		path = resolveAsset(path);
		var surface:Pointer<sdl.SDL_Surface> = null;
		#if sdl_image
		surface = SDL_image.load(path);
		#else
		surface = SDLUtil.loadBmp(path);
		#end
		if (surface == null) {
			trace("G2: could not load image \"" + path + "\": " + lastError());
			return null;
		}
		final target = forBottom && drcRenderer != null ? drcRenderer : renderer;
		final texture = SDL.createTextureFromSurface(target, surface);
		SDL.freeSurface(surface);
		if (texture == null) {
			trace("G2: could not create texture for \"" + path + "\": " + lastError());
			return null;
		}
		SDL.setTextureBlendMode(texture, SDL.BLENDMODE_BLEND);
		return texture;
	}

	public static inline function drawTexture(texture:Pointer<SDL_Texture>, x:Float, y:Float, w:Float, h:Float):Void {
		if (texture == null) return;
		SDLUtil.copy(activeRenderer(), texture, Std.int(screenX(x)), Std.int(screenY(y)), Std.int(w * cameraZoom), Std.int(h * cameraZoom));
	}

	public static inline function drawTexturePart(texture:Pointer<SDL_Texture>,
		srcX:Int, srcY:Int, srcW:Int, srcH:Int,
		x:Float, y:Float, w:Float, h:Float, angle:Float = 0, flip:Int = 0):Void {
		if (texture == null) return;
		SDLUtil.copyEx(activeRenderer(), texture,
			srcX, srcY, srcW, srcH,
			Std.int(screenX(x)), Std.int(screenY(y)), Std.int(w * cameraZoom), Std.int(h * cameraZoom),
			angle, flip);
	}

	/** Draws a solid rectangle on the current target. */
	public static function drawRect(x:Float, y:Float, w:Float, h:Float, color:G2Color, alpha:Float = 1, angle:Float = 0):Void {
		final texture = whiteTexture();
		if (texture == null || w == 0 || h == 0) return;
		final a = Std.int(G2Math.clamp(alpha * (color.alpha / 255.0), 0, 1) * 255);
		SDL.setTextureColorMod(texture, color.red, color.green, color.blue);
		SDL.setTextureAlphaMod(texture, a);
		SDLUtil.copyEx(activeRenderer(), texture, 0, 0, 1, 1,
			Std.int(screenX(x)), Std.int(screenY(y)), Std.int(w * cameraZoom), Std.int(h * cameraZoom), angle, 0);
	}

	/** Draws a solid rectangle outline. */
	public static function drawRectOutline(x:Float, y:Float, w:Float, h:Float, color:G2Color, alpha:Float = 1):Void {
		SDL.setRenderDrawColor(activeRenderer(), color.red, color.green, color.blue,
			Std.int(G2Math.clamp(alpha * (color.alpha / 255.0), 0, 1) * 255));
		SDLUtil.drawRect(activeRenderer(), Std.int(screenX(x)), Std.int(screenY(y)), Std.int(w * cameraZoom), Std.int(h * cameraZoom));
	}

	public static function drawLine(x1:Float, y1:Float, x2:Float, y2:Float, color:G2Color, alpha:Float = 1):Void {
		SDL.setRenderDrawColor(activeRenderer(), color.red, color.green, color.blue,
			Std.int(G2Math.clamp(alpha * (color.alpha / 255.0), 0, 1) * 255));
		SDLUtil.drawLine(activeRenderer(), Std.int(screenX(x1)), Std.int(screenY(y1)), Std.int(screenX(x2)), Std.int(screenY(y2)));
	}

	/** Draws text with the built-in 8x8 font. Returns the drawn width. */
	public static function drawText(text:String, x:Float, y:Float, color:G2Color, alpha:Float = 1, scaleX:Float = 1, scaleY:Float = 1):Float {
		final texture = fontTexture();
		if (texture == null || text == null || text.length == 0) return 0;
		final a = Std.int(G2Math.clamp(alpha * (color.alpha / 255.0), 0, 1) * 255);
		SDL.setTextureColorMod(texture, color.red, color.green, color.blue);
		SDL.setTextureAlphaMod(texture, a);

		var cx = x;
		var cy = y;
		var maxX = x;
		for (i in 0...text.length) {
			final c = text.charCodeAt(i);
			if (c == 10) { // \n
				cx = x;
				cy += 8 * scaleY;
				continue;
			}
			final gx = (c % 16) * 8;
			final gy = Std.int(c / 16) * 8;
			SDLUtil.copyEx(activeRenderer(), texture, gx, gy, 8, 8,
				Std.int(screenX(cx)), Std.int(screenY(cy)), Std.int(8 * scaleX * cameraZoom), Std.int(8 * scaleY * cameraZoom), 0, 0);
			cx += 8 * scaleX;
			if (cx > maxX) maxX = cx;
		}
		return maxX - x;
	}

	/** Width in pixels of a line of text with the built-in font. */
	public static function textWidth(text:String, scale:Float = 1):Float {
		if (text == null) return 0;
		var longest = 0;
		var current = 0;
		for (i in 0...text.length) {
			if (text.charCodeAt(i) == 10) {
				if (current > longest) longest = current;
				current = 0;
			} else current++;
		}
		if (current > longest) longest = current;
		return longest * 8 * scale;
	}

	// =====================================================================
	//  State helpers
	// =====================================================================

	public static function switchState(next:G2State):Void {
		if (next == null) return;
		G2Timer.reset();
		G2Tween.clear();
		if (state != null) state.destroy();
		caches.clear();
		(state = next).create();
	}

	public static function switchStateKeepCache(next:G2State):Void {
		if (next == null) return;
		G2Timer.reset();
		G2Tween.clear();
		if (state != null) state.destroy();
		(state = next).create();
	}

	public static function exitGame():Void {
		if (G2Game.shouldQuit) return;
		G2Game.shouldQuit = true;
		if (substate != null) substate.close();
		if (state != null) state.destroy();
		save.flush();
		caches.clear();
	}

	public static function overlaps(a:G2Object, b:G2Object):Bool {
		if (a == null || b == null || !a.visible || !b.visible) return false;
		return a.x < b.x + (b.width * b.scale.x) &&
		       a.x + (a.width * a.scale.x) > b.x &&
		       a.y < b.y + (b.height * b.scale.y) &&
		       a.y + (a.height * a.scale.y) > b.y;
	}

	public static function isTouching(obj:G2Object):Bool {
		if (obj == null || !obj.visible || !G2Input.touched) return false;
		return obj.x < G2Input.touchX &&
		       obj.x + (obj.width * obj.scale.x) > G2Input.touchX &&
		       obj.y < G2Input.touchY &&
		       obj.y + (obj.height * obj.scale.y) > G2Input.touchY;
	}

	public static function scanObjectsTouched(?objects:Array<G2Object>):Array<G2Object> {
		if (objects == null)
			objects = substate == null ? (state == null ? [] : state.members) : substate.members;
		return objects.filter(o -> isTouching(o));
	}

	public static function openURL(url:String):Int {
		trace("G2.openURL: " + url + " (the Wii U browser is a separate app)");
		return -1;
	}
}
