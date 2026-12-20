package sdl;

import cpp.Pointer;
import cpp.UInt32;
import cpp.ConstCharStar;

/**
   Minimal SDL2 bindings used by G2X on Wii U.

   Only calls that do not need C structs by value live here - the struct
   based calls are wrapped in `sdl.SDLUtil`.
**/
@:include("SDL2/SDL.h")
extern class SDL {
	public static inline var INIT_TIMER:UInt32 = 0x00000001;
	public static inline var INIT_AUDIO:UInt32 = 0x00000010;
	public static inline var INIT_VIDEO:UInt32 = 0x00000020;
	public static inline var INIT_JOYSTICK:UInt32 = 0x00000200;
	public static inline var INIT_EVENTS:UInt32 = 0x00004000;

	public static inline var WINDOWPOS_CENTERED:Int = 0x2FFF0000;
	public static inline var WINDOW_SHOWN:UInt32 = 0x00000004;
	public static inline var WINDOW_WIIU_GAMEPAD_ONLY:UInt32 = 0x01000000;
	public static inline var WINDOW_WIIU_TV_ONLY:UInt32 = 0x02000000;

	public static inline var RENDERER_ACCELERATED:UInt32 = 0x00000002;
	public static inline var RENDERER_PRESENTVSYNC:UInt32 = 0x00000004;

	public static inline var PIXELFORMAT_ARGB8888:UInt32 = 0x16362004;
	public static inline var TEXTUREACCESS_STATIC:Int = 0;
	public static inline var TEXTUREACCESS_STREAMING:Int = 1;
	public static inline var BLENDMODE_BLEND:Int = 1;

	public static inline var FLIP_NONE:Int = 0;
	public static inline var FLIP_HORIZONTAL:Int = 1;
	public static inline var FLIP_VERTICAL:Int = 2;

	@:native("SDL_Init") public static function init(flags:UInt32):Int;
	@:native("SDL_Quit") public static function quit():Void;
	@:native("SDL_GetError") public static function getError():ConstCharStar;

	@:native("SDL_CreateWindow") public static function createWindow(title:ConstCharStar, x:Int, y:Int, w:Int, h:Int, flags:UInt32):Pointer<SDL_Window>;
	@:native("SDL_DestroyWindow") public static function destroyWindow(window:Pointer<SDL_Window>):Void;

	@:native("SDL_CreateRenderer") public static function createRenderer(window:Pointer<SDL_Window>, index:Int, flags:UInt32):Pointer<SDL_Renderer>;
	@:native("SDL_DestroyRenderer") public static function destroyRenderer(renderer:Pointer<SDL_Renderer>):Void;
	@:native("SDL_RenderSetLogicalSize") public static function renderSetLogicalSize(renderer:Pointer<SDL_Renderer>, w:Int, h:Int):Int;
	@:native("SDL_SetRenderDrawColor") public static function setRenderDrawColor(renderer:Pointer<SDL_Renderer>, r:Int, g:Int, b:Int, a:Int):Int;
	@:native("SDL_RenderClear") public static function renderClear(renderer:Pointer<SDL_Renderer>):Int;
	@:native("SDL_RenderPresent") public static function renderPresent(renderer:Pointer<SDL_Renderer>):Void;
	@:native("SDL_SetRenderDrawBlendMode") public static function setRenderDrawBlendMode(renderer:Pointer<SDL_Renderer>, blendMode:Int):Int;

	@:native("SDL_CreateTexture") public static function createTexture(renderer:Pointer<SDL_Renderer>, format:UInt32, access:Int, w:Int, h:Int):Pointer<SDL_Texture>;
	@:native("SDL_CreateTextureFromSurface") public static function createTextureFromSurface(renderer:Pointer<SDL_Renderer>, surface:Pointer<SDL_Surface>):Pointer<SDL_Texture>;
	@:native("SDL_DestroyTexture") public static function destroyTexture(texture:Pointer<SDL_Texture>):Void;
	@:native("SDL_SetTextureBlendMode") public static function setTextureBlendMode(texture:Pointer<SDL_Texture>, blendMode:Int):Int;
	@:native("SDL_SetTextureColorMod") public static function setTextureColorMod(texture:Pointer<SDL_Texture>, r:Int, g:Int, b:Int):Int;
	@:native("SDL_SetTextureAlphaMod") public static function setTextureAlphaMod(texture:Pointer<SDL_Texture>, a:Int):Int;
	@:native("SDL_FreeSurface") public static function freeSurface(surface:Pointer<SDL_Surface>):Void;

	@:native("SDL_GetTicks") public static function getTicks():UInt32;
	@:native("SDL_Delay") public static function delay(ms:UInt32):Void;
	@:native("SDL_ShowCursor") public static function showCursor(toggle:Int):Int;
}
