package haxe3ds.services;

/**
   Wii U stub of the 3DS GFX service. Rendering is set up by G2/G2Game.
**/
class GFX {
	public static function init():Void {}

	public static function exit():Void {}

	public static var current3D(get, set):Bool;
	static function get_current3D():Bool return false;
	static function set_current3D(value:Bool):Bool return value;

	public static var isWide(get, set):Bool;
	static function get_isWide():Bool return true;
	static function set_isWide(value:Bool):Bool return value;
}
