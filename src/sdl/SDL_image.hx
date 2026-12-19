package sdl;

import cpp.Pointer;
import cpp.UInt32;
import cpp.ConstCharStar;

@:include("SDL2/SDL_image.h")
extern class SDL_image {
	public static inline var INIT_JPG:Int = 0x00000001;
	public static inline var INIT_PNG:Int = 0x00000002;

	@:native("IMG_Init") public static function init(flags:Int):Int;
	@:native("IMG_Quit") public static function quit():Void;
	@:native("IMG_Load") public static function load(file:ConstCharStar):Pointer<SDL_Surface>;
	@:native("IMG_GetError") public static function getError():ConstCharStar;
}
