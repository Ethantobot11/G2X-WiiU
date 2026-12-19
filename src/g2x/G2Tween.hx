package g2x;

class G2TweenEntry {
	public var from:Float;
	public var to:Float;
	public var duration:Float;
	public var elapsed:Float = 0;
	public var easing:Float->Float;
	public var onUpdate:Float->Void;
	public var onComplete:Void->Void;
	public var cancelled:Bool = false;

	public function new(from:Float, to:Float, duration:Float, onUpdate:Float->Void, easing:Float->Float, onComplete:Void->Void) {
		this.from = from;
		this.to = to;
		this.duration = duration;
		this.onUpdate = onUpdate;
		this.easing = easing;
		this.onComplete = onComplete;
	}
}

/**
   Value tweens driven by G2.deltaTime - a small `citro.backend.CitroTween`
   equivalent.
**/
class G2Tween {
	public static var cta:Array<G2TweenEntry> = [];

	public static function create(from:Float, to:Float, durationMs:Float, onUpdate:Float->Void,
		?easing:Float->Float, ?onComplete:Void->Void):G2TweenEntry {
		final entry = new G2TweenEntry(from, to, durationMs, onUpdate, easing == null ? easeOutQuad : easing, onComplete);
		cta.push(entry);
		onUpdate(from);
		return entry;
	}

	public static function cancel(entry:G2TweenEntry):Void {
		if (entry != null) entry.cancelled = true;
	}

	public static function update():Void {
		var i = cta.length - 1;
		while (i >= 0) {
			final entry = cta[i];
			if (entry.cancelled) {
				cta.splice(i, 1);
			} else {
				entry.elapsed += G2.deltaTime;
				var t = entry.duration <= 0 ? 1.0 : Math.min(entry.elapsed / entry.duration, 1);
				final value = entry.from + (entry.to - entry.from) * entry.easing(t);
				if (entry.onUpdate != null) entry.onUpdate(value);
				if (t >= 1) {
					cta.splice(i, 1);
					if (entry.onComplete != null) entry.onComplete();
				}
			}
			i--;
		}
	}

	public static function clear():Void
		cta.splice(0, cta.length);

	// ---- Easing functions ----
	public static inline function linear(t:Float):Float return t;
	public static inline function easeInQuad(t:Float):Float return t * t;
	public static inline function easeOutQuad(t:Float):Float return 1 - (1 - t) * (1 - t);
	public static inline function easeInOutQuad(t:Float):Float return t < 0.5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2;
	public static inline function easeInCubic(t:Float):Float return t * t * t;
	public static inline function easeOutCubic(t:Float):Float return 1 - Math.pow(1 - t, 3);
	public static function easeOutBack(t:Float):Float {
		final c1 = 1.70158;
		final c3 = c1 + 1;
		return 1 + c3 * Math.pow(t - 1, 3) + c1 * Math.pow(t - 1, 2);
	}
	public static function easeOutElastic(t:Float):Float {
		if (t == 0 || t == 1) return t;
		return Math.pow(2, -10 * t) * Math.sin((t * 10 - 0.75) * (2 * Math.PI / 3)) + 1;
	}
}
