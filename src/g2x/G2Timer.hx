package g2x;

class G2TimerEntry {
	public var duration:Float;
	public var elapsed:Float = 0;
	public var repeat:Bool;
	public var callback:Void->Void;
	public var onUpdate:Float->Void;
	public var cancelled:Bool = false;

	public function new(duration:Float, callback:Void->Void, repeat:Bool, ?onUpdate:Float->Void) {
		this.duration = duration;
		this.callback = callback;
		this.repeat = repeat;
		this.onUpdate = onUpdate;
	}
}

/**
   Simple frame based timers driven by G2.deltaTime.
**/
class G2Timer {
	static var entries:Array<G2TimerEntry> = [];

	public static function create(durationMs:Float, callback:Void->Void, ?repeat:Bool = false, ?onUpdate:Float->Void):G2TimerEntry {
		final entry = new G2TimerEntry(durationMs, callback, repeat, onUpdate);
		entries.push(entry);
		return entry;
	}

	public static function cancel(entry:G2TimerEntry):Void {
		if (entry == null) return;
		entry.cancelled = true;
	}

	public static function update():Void {
		var i = entries.length - 1;
		while (i >= 0) {
			final entry = entries[i];
			if (entry.cancelled) {
				entries.splice(i, 1);
			} else {
				entry.elapsed += G2.deltaTime;
				if (entry.onUpdate != null)
					entry.onUpdate(Math.min(entry.elapsed / entry.duration, 1));
				if (entry.elapsed >= entry.duration) {
					if (entry.repeat) entry.elapsed = 0;
					else entries.splice(i, 1);
					if (entry.callback != null) entry.callback();
				}
			}
			i--;
		}
	}

	public static function reset():Void
		entries.splice(0, entries.length);
}
