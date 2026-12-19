package wiiu;

/**
   File system locations on the Wii U.
**/
class Storage {
	/** SD card mount point. */
	public static inline var SD:String = "fs:/vol/external01/";
	/** The app's content folder (romfs when installed). */
	public static inline var CONTENT:String = "fs:/vol/content/";
	/** Save data mount point. */
	public static inline var SAVE:String = "fs:/vol/save/";
	/** USB storage. */
	public static inline var USB:String = "fs:/vol/usb01/";

	/** Where game files should be looked up. */
	public static function data(?sub:String = ""):String {
		#if romfs
		return "romfs:/" + sub;
		#else
		return SD + sub;
		#end
	}

	#if romfs
	@:headerInclude("romfs-wiiu.h")
	@:headerCode('')
	public static function romfsInit():Int
		return untyped __cpp__('romfsInit()');

	public static function romfsExit():Void
		untyped __cpp__('romfsExit()');
	#end
}
