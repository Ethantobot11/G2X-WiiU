package haxe3ds.services;

/**
   Wii U stub of the 3DS RomFS service. G2 handles romfs mounting on Wii U
   (see `-D romfs` and `wiiu.Storage`).
**/
class RomFS {
	public static function init():Int return 0;
	public static function exit():Int return 0;
}
