package g2x;

import wiiu.Time;

private typedef TimerMetadata = {
	targetTime:Int,
	osTime:Int,
	onComplete:Void->Void,
	loopsLeft:Int,
	ranInState:Bool
}

/**
 * Class for timer handlers and for callbacks.
 */
class G2Timer {
	static var timers:Array<TimerMetadata> = [];

	/**
	 * Creates a new timer specified from arguments provided.
	 * 
	 * Note:
	 * - If you use a small number, it will not run as per say 0.01 seconds, it triggers per frame.
	 * 
	 * @param seconds The current total of seconds to use.
	 * @param onComplete Callback function to use.
	 * @param loops How many loops do you wanna use? 0 or less for Infinite.
	 */
	public static function start(seconds:Float, onComplete:Void->Void, loops:Int = -1) {
		timers.push({
			targetTime: Std.int(seconds * 1000),
			osTime: Std.int(Time.millis()),
			onComplete: onComplete,
			loopsLeft: loops < 1 ? -1 : Std.int(Math.abs(loops)),
			ranInState: G2.substate == null
		});
	}

	/**
	 * Should not be used.
	 */
	public static function update() {
		if (timers.length == 0) {
			return;
		}

		final osTime:Int = Std.int(Time.millis());
		// Snapshot: callbacks may add or remove timers, and mutating the
		// array while iterating it can loop forever.
		final snapshot = timers.copy();
		for (timer in snapshot) {
			if (timers.indexOf(timer) < 0) {
				continue;
			}
			if (timer.ranInState == (G2.substate != null)) {
				continue;
			}

			if (osTime >= timer.osTime + timer.targetTime) {
				timer.osTime += timer.targetTime;

				// Remove before the callback, so a timer it creates is not
				// processed in this same frame. loopsLeft counts the runs
				// that are still due (so loops = 1 fires exactly once).
				if (timer.loopsLeft != -1) {
					if (timer.loopsLeft <= 1) {
						timers.remove(timer);
					} else {
						timer.loopsLeft--;
					}
				}

				timer.onComplete();
			}
		}
	}

	/**
	 * Reset the entire array for timers.
	 */
	public static function reset() {
		timers = [];
	}
}