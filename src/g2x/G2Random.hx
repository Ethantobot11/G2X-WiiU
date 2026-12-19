package g2x;

/**
   Deterministic pseudo random generator (xorshift32).
**/
class G2Random {
	var state:Int;

	public function new(?seed:Int) {
		setSeed(seed == null ? Std.int(Date.now().getTime()) : seed);
	}

	public function setSeed(seed:Int):Void {
		state = seed;
		if (state == 0) state = 0x1234567;
	}

	public function nextInt():Int {
		// xorshift32
		var x = state;
		x ^= (x << 13);
		x ^= (x >>> 17);
		x ^= (x << 5);
		state = x;
		return x & 0x7FFFFFFF;
	}

	/** Random float in [0, 1). */
	public function float(?min:Float = 0.0, ?max:Float = 1.0):Float
		return min + (nextInt() / 2147483647.0) * (max - min);

	/** Random int in [min, max] (inclusive). */
	public function int(min:Int, max:Int):Int {
		if (max <= min) return min;
		return min + nextInt() % (max - min + 1);
	}

	public function chance(probability:Float):Bool
		return float() < probability;

	public function pick<T>(array:Array<T>):T {
		if (array == null || array.length == 0) return null;
		return array[int(0, array.length - 1)];
	}

	public function shuffle<T>(array:Array<T>):Array<T> {
		if (array == null) return array;
		var i = array.length - 1;
		while (i > 0) {
			final j = int(0, i);
			final tmp = array[i];
			array[i] = array[j];
			array[j] = tmp;
			i--;
		}
		return array;
	}
}
