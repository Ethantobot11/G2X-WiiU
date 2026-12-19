package g2x.math;

class G2Math {
	public static inline function clamp(value:Float, min:Float, max:Float):Float
		return value < min ? min : (value > max ? max : value);

	public static inline function clampInt(value:Int, min:Int, max:Int):Int
		return value < min ? min : (value > max ? max : value);

	public static inline function lerp(from:Float, to:Float, t:Float):Float
		return from + (to - from) * t;

	public static inline function approach(value:Float, target:Float, amount:Float):Float {
		if (value < target)
			return Std.int(Math.min(value + amount, target) * 1000) / 1000;
		return Std.int(Math.max(value - amount, target) * 1000) / 1000;
	}

	public static inline function snap(value:Float, grid:Float):Float
		return grid == 0 ? value : Math.round(value / grid) * grid;

	public static function distance(x1:Float, y1:Float, x2:Float, y2:Float):Float {
		final dx = x2 - x1, dy = y2 - y1;
		return Math.sqrt(dx * dx + dy * dy);
	}

	public static function angle(x1:Float, y1:Float, x2:Float, y2:Float):Float
		return Math.atan2(y2 - y1, x2 - x1) * 180 / Math.PI;

	public static inline function sign(value:Float):Int
		return value < 0 ? -1 : (value > 0 ? 1 : 0);

	public static inline function wrap(value:Float, min:Float, max:Float):Float {
		final range = max - min;
		if (range == 0) return min;
		return min + (value - min) % range;
	}
}
