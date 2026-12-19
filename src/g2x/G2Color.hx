package g2x;

import cpp.UInt8;
import cpp.UInt32;
import g2x.math.G2Math;

/**
   ARGB color, same layout as `citro.backend.CitroColor` (0xAARRGGBB).
**/
enum abstract G2Color(UInt32) from UInt32 to UInt32 {
	public static inline var WHITE:G2Color = 0xFFFFFFFF;
	public static inline var BLACK:G2Color = 0xFF000000;
	public static inline var RED:G2Color = 0xFFFF0000;
	public static inline var GREEN:G2Color = 0xFF00FF00;
	public static inline var BLUE:G2Color = 0xFF0000FF;
	public static inline var YELLOW:G2Color = 0xFFFFFF00;
	public static inline var ORANGE:G2Color = 0xFFFFA500;
	public static inline var PURPLE:G2Color = 0xFF800080;
	public static inline var GRAY:G2Color = 0xFF808080;
	public static inline var TRANSPARENT:G2Color = 0x00000000;

	public var alpha(get, set):UInt8;
	function get_alpha():UInt8 return (this >> 24) & 0xFF;
	inline function set_alpha(alpha:UInt8):UInt8 {
		this &= 0x00FFFFFF;
		this |= Std.int(G2Math.clampInt(alpha, 0, 0xFF)) << 24;
		return alpha;
	}

	public var red(get, set):UInt8;
	function get_red():UInt8 return (this >> 16) & 0xFF;
	inline function set_red(red:UInt8):UInt8 {
		this &= 0xFF00FFFF;
		this |= Std.int(G2Math.clampInt(red, 0, 0xFF)) << 16;
		return red;
	}

	public var green(get, set):UInt8;
	function get_green():UInt8 return (this >> 8) & 0xFF;
	inline function set_green(green:UInt8):UInt8 {
		this &= 0xFFFF00FF;
		this |= Std.int(G2Math.clampInt(green, 0, 0xFF)) << 8;
		return green;
	}

	public var blue(get, set):UInt8;
	function get_blue():UInt8 return this & 0xFF;
	inline function set_blue(blue:UInt8):UInt8 {
		this &= 0xFFFFFF00;
		this |= Std.int(G2Math.clampInt(blue, 0, 0xFF));
		return blue;
	}

	public static inline function fromRGB(r:Int, g:Int, b:Int, a:Int = 255):G2Color {
		return (G2Math.clampInt(a, 0, 0xFF) << 24) |
		       (G2Math.clampInt(r, 0, 0xFF) << 16) |
		       (G2Math.clampInt(g, 0, 0xFF) << 8) |
		       G2Math.clampInt(b, 0, 0xFF);
	}

	public static function fromHSV(h:Float, s:Float, v:Float, a:Int = 255):G2Color {
		final c = v * s;
		final x = c * (1 - Math.abs((h / 60) % 2 - 1));
		final m = v - c;
		var r = 0.0, g = 0.0, b = 0.0;
		if (h >= 0 && h < 60) { r = c; g = x; b = 0; }
		else if (h >= 60 && h < 120) { r = x; g = c; b = 0; }
		else if (h >= 120 && h < 180) { r = 0; g = c; b = x; }
		else if (h >= 180 && h < 240) { r = 0; g = x; b = c; }
		else if (h >= 240 && h < 300) { r = x; g = 0; b = c; }
		else if (h >= 300 && h < 360) { r = c; g = 0; b = x; }
		return fromRGB(Std.int((r + m) * 255), Std.int((g + m) * 255), Std.int((b + m) * 255), a);
	}

	public static function lerp(from:G2Color, to:G2Color, t:Float):G2Color {
		final k = G2Math.clamp(t, 0.0, 1.0);
		return fromRGB(
			Std.int(from.red + (to.red - from.red) * k),
			Std.int(from.green + (to.green - from.green) * k),
			Std.int(from.blue + (to.blue - from.blue) * k),
			Std.int(from.alpha + (to.alpha - from.alpha) * k)
		);
	}

	public function toHexStr(includeAlpha:Bool = false):String {
		if (includeAlpha) return '#' + StringTools.hex(this, 8);
		return '#' + StringTools.hex(this & 0x00FFFFFF, 6);
	}

	public function toString():String return toHexStr(true);
}
